#!/usr/bin/env bash
# Controle da execução na Azure (ver infra/README.md). Roda na máquina local.
#
#   scripts/cloud.sh up                 liga as VMs pagas (vbt-sync, vbt-async) e espera o SSH
#   scripts/cloud.sh down               desaloca as VMs pagas (para a cobrança de compute)
#   scripts/cloud.sh status             estado das VMs do grupo
#   scripts/cloud.sh ssh front|sync|async [cmd...]   SSH (alvos via jump host no front)
#   scripts/cloud.sh setup              instala Docker/k6/Node/swap (idempotente; 1ª vez e após recriar)
#   scripts/cloud.sh sync               envia repo + dataset (sem snapshots) local -> front -> alvos
#   scripts/cloud.sh bootstrap          prepara tudo após o 1º sync: vendor, snapshots, cAdvisor,
#                                       observabilidade e serviço do painel no front
#   scripts/cloud.sh run <args do make> roda um alvo do Makefile no front com o ambiente da nuvem
#   scripts/cloud.sh pull               traz code/k6/results do front para code/k6/results-azure
#   scripts/cloud.sh destroy            apaga as VMs pagas por inteiro (custo zero parado); guarda
#                                       os snapshots no front (= scripts/servidores-down.sh)
#   scripts/cloud.sh egress on|off      IP de saída dos alvos (só para setup/build sem cache; ~US$ 3,6/mês cada)
#   scripts/cloud.sh create             recria as VMs pagas e prepara tudo (= scripts/servidores-up.sh)
#
# O front (free tier) nunca é desligado por este script.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../infra/azure/env.sh
. "$ROOT/infra/azure/env.sh"

log() { printf '[cloud] %s\n' "$*" >&2; }
die() { log "erro: $*"; exit 1; }

FRONT_IP=""
front_ip() { [ -n "$FRONT_IP" ] || FRONT_IP="$(vbt_front_public_ip)"; [ -n "$FRONT_IP" ] || die "front sem IP público"; echo "$FRONT_IP"; }
SSH_OPTS=(-o StrictHostKeyChecking=accept-new -o ConnectTimeout=10 -o ServerAliveInterval=30)

ssh_to() {
  local target="$1"; shift
  local front; front="$(front_ip)"
  case "$target" in
    front) ssh "${SSH_OPTS[@]}" "$VBT_USER@$front" "$@" ;;
    sync|async) ssh "${SSH_OPTS[@]}" -J "$VBT_USER@$front" "$VBT_USER@$(vbt_ip_of "$target")" "$@" ;;
    *) die "alvo inválido: $target (front|sync|async)" ;;
  esac
}

# Comando no front com o ambiente da nuvem (mesmo do serviço do painel).
on_front() { ssh_to front "cd $VBT_REMOTE_DIR && set -a && . infra/azure/front.env && set +a && $*"; }

# Comando longo no front, destacado (nohup): queda do SSH local não mata o job. Acompanha o log
# por polling e devolve o código de saída do job. Log em dashboard/runs/job-<nome>.log no front.
on_front_job() {
  local name="$1"; shift
  local logf="$VBT_REMOTE_DIR/dashboard/runs/job-$name.log" rcf="$VBT_REMOTE_DIR/dashboard/runs/job-$name.rc"
  local seen=0 rc out
  # ';' e não '&&' antes do nohup: com '&&', o '&' manda a lista inteira para segundo plano, que
  # segura o canal do SSH e trava o lançamento.
  ssh_to front "mkdir -p $VBT_REMOTE_DIR/dashboard/runs; rm -f $rcf; cd $VBT_REMOTE_DIR || exit 1; \
    nohup bash -c 'set -a; . infra/azure/front.env; set +a; $*; echo \$? > $rcf' > $logf 2>&1 < /dev/null &"
  while :; do
    sleep 10
    # Falha transitória de SSH: tenta de novo no próximo ciclo.
    out="$(ssh_to front "tail -n +$((seen + 1)) $logf; echo __RC=\$(cat $rcf 2>/dev/null)" 2>/dev/null)" || continue
    rc="${out##*__RC=}"; rc="${rc//[[:space:]]/}"; out="${out%__RC=*}"
    [ -z "$out" ] || { printf '%s' "$out"; seen=$((seen + $(printf '%s' "$out" | wc -l))); }
    [ -z "$rc" ] || { [ "$rc" = 0 ] || log "job $name falhou (rc=$rc)"; return "$rc"; }
  done
}

# Saída para a internet dos alvos (apt, imagens, composer, build). VNets novas da Azure não têm
# acesso de saída padrão; um IP público temporário custa US$ 0,005/h e só existe com a VM ligada.
# A entrada continua bloqueada pelo vbt-target-nsg (só VNet).
egress_on() {
  local vm="$1"
  exists_pip "$vm" || az network public-ip create -g "$VBT_RG" -n "$vm-egress" --sku Standard -o none
  az network nic ip-config update -g "$VBT_RG" --nic-name "${vm}VMNic" -n "ipconfig$vm" \
    --public-ip-address "$vm-egress" -o none
}
egress_off() {
  local vm="$1"
  exists_pip "$vm" || return 0
  az network nic ip-config update -g "$VBT_RG" --nic-name "${vm}VMNic" -n "ipconfig$vm" \
    --remove publicIpAddress -o none
  az network public-ip delete -g "$VBT_RG" -n "$vm-egress" -o none
}
exists_pip() { az network public-ip show -g "$VBT_RG" -n "$1-egress" -o none >/dev/null 2>&1; }
paid_ids() { for vm in "${VBT_PAID[@]}"; do az vm show -g "$VBT_RG" -n "$vm" --query id -o tsv; done; }

cmd_up() {
  log "ligando ${VBT_PAID[*]}"
  # shellcheck disable=SC2046
  az vm start --ids $(paid_ids) -o none
  for vm in "${VBT_PAID[@]}"; do egress_on "$vm"; done
  for t in sync async; do
    for _ in $(seq 1 30); do ssh_to "$t" true 2>/dev/null && break; sleep 5; done
    ssh_to "$t" true || die "$t sem SSH"
  done
  log "alvos prontos. Lembrete: scripts/cloud.sh down ao terminar (o front desaloca às 06:00 UTC)."
}

cmd_down() {
  if [ "${FORCE:-0}" != 1 ] && ssh_to front pgrep -x k6 >/dev/null 2>&1; then
    die "k6 rodando no front; espere terminar ou use FORCE=1"
  fi
  log "desalocando ${VBT_PAID[*]} e removendo IPs de saída"
  # shellcheck disable=SC2046
  az vm deallocate --ids $(paid_ids) -o none
  for vm in "${VBT_PAID[@]}"; do egress_off "$vm"; done
  cmd_status
}

cmd_status() {
  az vm list -d -g "$VBT_RG" --query "[].{vm:name,tamanho:hardwareProfile.vmSize,estado:powerState,ip_privado:privateIps,ip_publico:publicIps}" -o table
  local left; left="$(az network public-ip list -g "$VBT_RG" --query "[?ends_with(name,'-egress')].name" -o tsv)"
  [ -z "$left" ] || log "IPs de saída ativos (cobram US\$ 0,005/h cada): $(echo $left)"
}

# Chave do front para falar com os alvos (DOCKER_HOST=ssh://, rsync); gerada no próprio front.
ensure_front_key() {
  local pub
  ssh_to front "grep -q ServerAliveInterval ~/.ssh/config 2>/dev/null || printf 'Host 10.42.0.*\n  ServerAliveInterval 30\n' >> ~/.ssh/config"
  pub="$(ssh_to front 'test -f ~/.ssh/id_ed25519 || ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519; cat ~/.ssh/id_ed25519.pub')"
  for t in "$@"; do
    ssh_to "$t" "grep -qxF '$pub' ~/.ssh/authorized_keys || echo '$pub' >> ~/.ssh/authorized_keys"
    ssh_to front "ssh-keygen -F $(vbt_ip_of "$t") >/dev/null || ssh-keyscan -t ed25519 $(vbt_ip_of "$t") >> ~/.ssh/known_hosts 2>/dev/null"
  done
}

cmd_sync() {
  local front; front="$(front_ip)"
  log "local -> front: arquivos do repo (git ls-files) + dataset sem snapshots"
  (cd "$ROOT" && git ls-files -co --exclude-standard -z \
    | rsync -a --from0 --files-from=- -e "ssh ${SSH_OPTS[*]}" ./ "$VBT_USER@$front:$VBT_REMOTE_DIR/")
  rsync -a --exclude snapshots -e "ssh ${SSH_OPTS[*]}" "$ROOT/code/dataset/out/" \
    "$VBT_USER@$front:$VBT_REMOTE_DIR/code/dataset/out/"
  # Snapshots locais (só se o front ainda não tem): bootstrap copia aos alvos sem refazer o seed.
  if [ -d "$ROOT/code/dataset/out/snapshots" ]; then
    rsync -a --ignore-existing -e "ssh ${SSH_OPTS[*]}" "$ROOT/code/dataset/out/snapshots/" \
      "$VBT_USER@$front:$VBT_REMOTE_DIR/code/dataset/out/snapshots/"
  fi
  # Alvos desligados ficam para o próximo sync (cmd_up não sincroniza sozinho).
  local running=()
  for t in sync async; do
    [ "$(az vm show -d -g "$VBT_RG" -n "vbt-$t" --query powerState -o tsv)" = "VM running" ] \
      && running+=("$t") || log "vbt-$t desligada: sync só do front (rode de novo após cloud.sh up)"
  done
  [ "${#running[@]}" -gt 0 ] || return 0
  ensure_front_key "${running[@]}"
  for t in "${running[@]}"; do
    log "front -> $t"
    ssh_to front "rsync -a --exclude code/dataset/out/snapshots --exclude code/k6/results --exclude dashboard/runs \
      $VBT_REMOTE_DIR/ $VBT_USER@$(vbt_ip_of "$t"):$VBT_REMOTE_DIR/"
  done
}

cmd_setup() {
  ssh_to front bash -s < "$ROOT/infra/azure/setup-front.sh"
  for t in sync async; do ssh_to "$t" bash -s < "$ROOT/infra/azure/setup-target.sh"; done
  log "pacotes e docker prontos nas 3 VMs"
}

cmd_bootstrap() {
  log "sync: vendor do Laravel (montado do host no container)"
  ssh_to sync "cd $VBT_REMOTE_DIR/backends/laravel-sync && CORPUS_DIR=$VBT_REMOTE_DIR/code/dataset/out \
    docker compose -p tcc-viral-sync -f compose.benchmark.yaml run --rm --no-deps -T --entrypoint composer api1 \
    install --no-dev --optimize-autoloader --no-interaction --no-progress"
  for t in sync async; do
    log "$t: cAdvisor"
    ssh_to "$t" "cd $VBT_REMOTE_DIR && BIND_ADDR=$(vbt_ip_of "$t") docker compose -f observability/compose.target.yaml up -d"
    # Cópia do snapshot guardada no front (sobrevive ao destroy): recriar o alvo não refaz o seed.
    if ssh_to front "test -f $(snap_of "$t")"; then
      log "$t: snapshot copiado do front"
      ssh_to front "ssh $VBT_USER@$(vbt_ip_of "$t") mkdir -p $VBT_SNAPSHOTS && \
        rsync -a $(snap_of "$t") $VBT_USER@$(vbt_ip_of "$t"):$VBT_SNAPSHOTS/"
    else
      log "$t: snapshot (fora do orçamento medido)"
      on_front_job "snapshot-$t" "scripts/viral.sh snapshot $t"
      save_snapshot "$t"
    fi
  done
  log "front: observabilidade (Prometheus, Grafana, cAdvisor)"
  on_front_job obs-up "scripts/viral.sh obs up"
  log "front: serviço do painel"
  ssh_to front "sudo install -m 644 $VBT_REMOTE_DIR/infra/azure/vbt-dashboard.service /etc/systemd/system/ \
    && sudo systemctl daemon-reload && sudo systemctl enable --now vbt-dashboard && sudo systemctl restart vbt-dashboard"
  if [ "${AUTO_DEALLOCATE:-0}" != 1 ]; then
    ssh_to front "sudo systemctl disable --now vbt-auto-deallocate.timer 2>/dev/null || true"
    log "front: sem timer de desalocação (AUTO_DEALLOCATE=1 para ligar)"; return 0
  fi
  log "front: timer de desalocação das pagas (06:00 UTC)"
  ssh_to front "sudo install -m 644 $VBT_REMOTE_DIR/infra/azure/vbt-auto-deallocate.service \
    $VBT_REMOTE_DIR/infra/azure/vbt-auto-deallocate.timer /etc/systemd/system/ \
    && sudo systemctl daemon-reload && sudo systemctl enable --now vbt-auto-deallocate.timer"
}

VBT_SNAPSHOTS="$VBT_REMOTE_DIR/code/dataset/out/snapshots"
snap_of() { [ "$1" = sync ] && echo "$VBT_SNAPSHOTS/sync-mysql.tar" || echo "$VBT_SNAPSHOTS/async-neo4j.tar"; }
vm_exists() { az vm show -g "$VBT_RG" -n "vbt-$1" -o none >/dev/null 2>&1; }

# Snapshot do alvo -> front (o volume no alvo pertence ao root do docker; o tar é legível).
save_snapshot() {
  local t="$1"
  ssh_to front "mkdir -p $VBT_SNAPSHOTS && rsync -a $VBT_USER@$(vbt_ip_of "$t"):$(snap_of "$t") $VBT_SNAPSHOTS/"
  log "$t: snapshot guardado no front"
}

# Host key nova a cada VM recriada no mesmo IP: limpa as entradas antigas (local e front).
forget_host_keys() {
  local t
  for t in "$@"; do
    ssh-keygen -R "$(vbt_ip_of "$t")" >/dev/null 2>&1 || true
    ssh_to front "ssh-keygen -R $(vbt_ip_of "$t") >/dev/null 2>&1 || true"
  done
}

# Apaga as VMs pagas por inteiro (VM, disco, NIC, IP de saída): parado, o custo delas vai a zero.
# Front, rede, dataset, snapshots (copiados para o front) e resultados ficam.
cmd_destroy() {
  if [ "${FORCE:-0}" != 1 ] && ssh_to front pgrep -x k6 >/dev/null 2>&1; then
    die "k6 rodando no front; espere terminar ou use FORCE=1"
  fi
  local t vm disk
  for t in sync async; do
    vm="vbt-$t"
    vm_exists "$t" || { log "$vm já não existe"; continue; }
    if ! ssh_to front "test -f $(snap_of "$t")"; then
      log "$vm: guardando snapshot no front antes de apagar"
      [ "$(az vm show -d -g "$VBT_RG" -n "$vm" --query powerState -o tsv)" = "VM running" ] \
        || az vm start -g "$VBT_RG" -n "$vm" -o none
      for _ in $(seq 1 30); do ssh_to "$t" true 2>/dev/null && break; sleep 5; done
      save_snapshot "$t"
    fi
    disk="$(az vm show -g "$VBT_RG" -n "$vm" --query storageProfile.osDisk.name -o tsv)"
    log "$vm: apagando VM, disco e NIC"
    az vm delete -g "$VBT_RG" -n "$vm" --yes -o none
    az disk delete -g "$VBT_RG" -n "$disk" --yes -o none
    az network nic delete -g "$VBT_RG" -n "${vm}VMNic" -o none 2>/dev/null || true
    az network public-ip delete -g "$VBT_RG" -n "$vm-egress" -o none 2>/dev/null || true
  done
  forget_host_keys sync async
  cmd_status
}

# Recria as VMs pagas e deixa tudo pronto para rodar (snapshot vem do front, sem refazer o seed).
cmd_create() {
  local missing=() t
  for t in sync async; do vm_exists "$t" || missing+=("$t"); done
  if [ "${#missing[@]}" -gt 0 ]; then
    "$ROOT/infra/azure/provision.sh"
    forget_host_keys "${missing[@]}"
  fi
  cmd_up
  for t in sync async; do ssh_to "$t" bash -s < "$ROOT/infra/azure/setup-target.sh"; done
  cmd_sync
  cmd_bootstrap
  log "alvos prontos. Ao terminar: scripts/servidores-down.sh"
}

cmd_run() { on_front_job "run-$(date -u +%Y%m%dT%H%M%SZ)" "make $(printf '%q ' "$@")"; }

cmd_pull() {
  local front; front="$(front_ip)"
  mkdir -p "$ROOT/code/k6/results-azure"
  rsync -a -e "ssh ${SSH_OPTS[*]}" "$VBT_USER@$front:$VBT_REMOTE_DIR/code/k6/results/" "$ROOT/code/k6/results-azure/"
  log "resultados em code/k6/results-azure/"
}

case "${1:-}" in
  up) cmd_up ;;
  down) cmd_down ;;
  status) cmd_status ;;
  ssh) shift; ssh_to "${1:?front|sync|async}" "${@:2}" ;;
  setup) cmd_setup ;;
  sync) cmd_sync ;;
  bootstrap) cmd_bootstrap ;;
  run) shift; cmd_run "$@" ;;
  pull) cmd_pull ;;
  create) cmd_create ;;
  egress) for vm in "${VBT_PAID[@]}"; do "egress_${2:?on|off}" "$vm"; done; cmd_status ;;
  destroy) cmd_destroy ;;
  *) sed -n '2,20p' "$0"; exit 1 ;;
esac
