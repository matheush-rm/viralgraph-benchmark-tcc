#!/usr/bin/env bash
# DNS e acesso do painel (vbt-front) via Cloudflare, idempotente. Roda na máquina local.
#   1. Tunnel remotamente gerenciado "vbt-front" -> http://127.0.0.1:8765 no front (sem porta aberta)
#   2. CNAME proxied $HOSTNAME -> <tunnel>.cfargotunnel.com
#   3. cloudflared no front como serviço
#   4. Opcional (ACCESS_EMAILS="a@x b@y"): Cloudflare Access exigindo login (OTP por e-mail) em
#      /lab e /api, com /api/dataset público. Padrão: painel inteiro público; o servidor aceita
#      um run por vez (409 se ocupado) e valida os parâmetros por lista fixa.
# Requer o CLI `cf` (Node 24: `nvm use 24`).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ZONE="${ZONE:-matheushrm.dev}"
HOSTNAME="${HOSTNAME_FRONT:-viralgraph-benchmark-tcc.$ZONE}"
TUNNEL_NAME=vbt-front
ACCESS_EMAILS="${ACCESS_EMAILS:-}"

log() { printf '[cloudflare] %s\n' "$*" >&2; }
# A saída do cf traz linhas de metadados (ex.: result_info) antes do JSON: corta até a primeira
# linha que começa com { ou [.
cfj() { cf "$@" 2>&1 | python3 -c 'import re,sys;t=sys.stdin.read();m=re.search(r"^[\[{]",t,re.M);print(t[m.start():] if m else t)'; }

tunnel_id="$(cfj tunnels list | jq -r --arg n "$TUNNEL_NAME" '[.[] | select(.name == $n and .deleted_at == null)][0].id // empty')"
if [ -z "$tunnel_id" ]; then
  tunnel_id="$(cfj tunnels create --body "$(jq -cn --arg n "$TUNNEL_NAME" '{name: $n, config_src: "cloudflare"}')" | jq -r .id)"
  log "tunnel criado: $tunnel_id"
else
  log "tunnel existente: $tunnel_id"
fi

cfj tunnels config update "$tunnel_id" --body "$(jq -cn --arg h "$HOSTNAME" '{config: {ingress: [
  {hostname: $h, service: "http://127.0.0.1:8765"}, {service: "http_status:404"}]}}')" >/dev/null
log "ingress: $HOSTNAME -> 127.0.0.1:8765"

record="$(jq -cn --arg n "$HOSTNAME" --arg c "$tunnel_id.cfargotunnel.com" \
  '{type: "CNAME", name: $n, content: $c, proxied: true, ttl: 1, comment: "viralgraph-benchmark-tcc (vbt-front)"}')"
record_id="$(cfj dns records list -z "$ZONE" | jq -r --arg n "$HOSTNAME" '[.[] | select(.name == $n)][0].id // empty')"
if [ -z "$record_id" ]; then
  cfj dns records create -z "$ZONE" --body "$record" >/dev/null
else
  cfj dns records update "$record_id" -z "$ZONE" --body "$record" >/dev/null
fi
log "dns: $HOSTNAME (CNAME proxied)"

token="$(cf tunnels token get "$tunnel_id" 2>&1 | grep -oE 'ey[A-Za-z0-9_=-]{40,}' | head -1)"
[ -n "$token" ] || { log "erro: token do tunnel não obtido"; exit 1; }
"$ROOT/scripts/cloud.sh" ssh front bash -s <<EOF
set -e
if ! command -v cloudflared >/dev/null; then
  curl -fsSL https://pkg.cloudflare.com/cloudflare-main.gpg | sudo tee /usr/share/keyrings/cloudflare-main.gpg >/dev/null
  echo 'deb [signed-by=/usr/share/keyrings/cloudflare-main.gpg] https://pkg.cloudflare.com/cloudflared any main' \
    | sudo tee /etc/apt/sources.list.d/cloudflared.list >/dev/null
  sudo apt-get update -qq && sudo apt-get install -y -qq cloudflared >/dev/null
fi
systemctl is-enabled cloudflared >/dev/null 2>&1 || sudo cloudflared service install '$token'
sudo systemctl restart cloudflared
EOF
log "cloudflared ativo no front"

if [ -z "$ACCESS_EMAILS" ]; then
  log "pronto: https://$HOSTNAME/ (painel público, sem Access)"
  exit 0
fi

# Access: o destino mais específico vence; /api/dataset fica fora da proteção (bypass para todos).
upsert_app() {
  local name="$1" body="$2" id
  id="$(cfj zero-trust access applications list | jq -r --arg n "$name" '[.[] | select(.name == $n)][0].id // empty')"
  if [ -z "$id" ]; then
    cfj zero-trust access applications create --body "$body" >/dev/null
  else
    cfj zero-trust access applications update "$id" --body "$body" >/dev/null
  fi
  log "access: $name"
}
include="$(printf '%s\n' $ACCESS_EMAILS | jq -R '{email: {email: .}}' | jq -cs .)"
upsert_app "vbt-lab" "$(jq -cn --arg h "$HOSTNAME" --argjson inc "$include" '{name: "vbt-lab", type: "self_hosted",
  domain: "\($h)/lab", self_hosted_domains: ["\($h)/lab", "\($h)/api"], session_duration: "24h",
  policies: [{name: "autores", decision: "allow", include: $inc}]}')"
upsert_app "vbt-dataset-publico" "$(jq -cn --arg h "$HOSTNAME" '{name: "vbt-dataset-publico", type: "self_hosted",
  domain: "\($h)/api/dataset", session_duration: "24h",
  policies: [{name: "publico", decision: "bypass", include: [{everyone: {}}]}]}')"

log "pronto: https://$HOSTNAME/ (público) e https://$HOSTNAME/lab (Access)"
