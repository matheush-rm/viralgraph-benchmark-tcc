#!/usr/bin/env bash
# Cria (uma vez, idempotente) a infraestrutura da execução na Azure: RG, VNet, NSGs e 3 VMs.
#   vbt-front  B2pts_v2 ARM (free tier)  IP público, SSH só do IP de quem provisiona
#   vbt-sync   B2ats_v2                  sem IP público, entrada só da VNet
#   vbt-async  B2ats_v2                  sem IP público, entrada só da VNet
# Depois: scripts/cloud.sh setup && sync && bootstrap (ver infra/README.md).
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=env.sh
. "$HERE/env.sh"

log() { printf '[provision] %s\n' "$*" >&2; }
exists() { "$@" -o none >/dev/null 2>&1; }

[ -f "$VBT_SSH_PUBKEY" ] || { log "chave pública ausente: $VBT_SSH_PUBKEY"; exit 1; }
MY_IP="${MY_IP:-$(curl -fsS https://api.ipify.org)}"

exists az group show -n "$VBT_RG" || az group create -n "$VBT_RG" -l "$VBT_LOCATION" -o none
log "rg $VBT_RG em $VBT_LOCATION"

exists az network vnet show -g "$VBT_RG" -n "$VBT_VNET" || az network vnet create -g "$VBT_RG" -n "$VBT_VNET" \
  --address-prefixes "$VBT_PREFIX" --subnet-name "$VBT_SUBNET" --subnet-prefixes "$VBT_PREFIX" -o none

# Alvos: regras padrão do NSG (VNet liberada, internet negada na entrada).
exists az network nsg show -g "$VBT_RG" -n vbt-target-nsg || az network nsg create -g "$VBT_RG" -n vbt-target-nsg -o none
exists az network nsg show -g "$VBT_RG" -n vbt-front-nsg || az network nsg create -g "$VBT_RG" -n vbt-front-nsg -o none
# SSH do front: só o IP atual (rodar de novo atualiza a regra se o IP mudar).
az network nsg rule create -g "$VBT_RG" --nsg-name vbt-front-nsg -n ssh-admin --priority 100 \
  --access Allow --protocol Tcp --direction Inbound --destination-port-ranges 22 \
  --source-address-prefixes "$MY_IP/32" -o none
log "nsg: ssh do front liberado para $MY_IP"

create_vm() {
  local spec="$1" nsg="$2" public="$3"
  local name size ip disk sku
  name="$(vbt_field "$spec" 0)"; size="$(vbt_field "$spec" 1)"; ip="$(vbt_field "$spec" 2)"
  disk="$(vbt_field "$spec" 3)"; sku="$(vbt_field "$spec" 4)"
  local image="$VBT_IMAGE"; [ "$(vbt_field "$spec" 5)" = arm64 ] && image="$VBT_IMAGE_ARM"
  if exists az vm show -g "$VBT_RG" -n "$name"; then log "$name já existe"; return; fi
  log "criando $name ($size, $ip, disco ${disk}G $sku)"
  local pip=(--public-ip-address "")
  [ "$public" = yes ] && pip=(--public-ip-address "$name-ip" --public-ip-sku Standard)
  az vm create -g "$VBT_RG" -n "$name" -l "$VBT_LOCATION" --size "$size" --image "$image" \
    --admin-username "$VBT_USER" --ssh-key-values "$VBT_SSH_PUBKEY" \
    --vnet-name "$VBT_VNET" --subnet "$VBT_SUBNET" --private-ip-address "$ip" --nsg "$nsg" "${pip[@]}" \
    --os-disk-size-gb "$disk" --storage-sku "$sku" -o none
}

create_vm "$VBT_FRONT" vbt-front-nsg yes
create_vm "$VBT_SYNC"  vbt-target-nsg no
create_vm "$VBT_ASYNC" vbt-target-nsg no

# Auto-shutdown da Azure (DevTestLab) não existe em chilecentral: o front desaloca as pagas
# por timer (infra/azure/auto-deallocate.sh), com managed identity restrita a essas VMs.
az vm identity assign -g "$VBT_RG" -n vbt-front -o none
FRONT_PRINCIPAL="$(az vm show -g "$VBT_RG" -n vbt-front --query identity.principalId -o tsv)"
for vm in "${VBT_PAID[@]}"; do
  scope="$(az vm show -g "$VBT_RG" -n "$vm" --query id -o tsv)"
  [ -n "$(az role assignment list --assignee "$FRONT_PRINCIPAL" --scope "$scope" \
      --role "Virtual Machine Contributor" --query '[0].id' -o tsv)" ] && continue
  az role assignment create --assignee-object-id "$FRONT_PRINCIPAL" --assignee-principal-type ServicePrincipal \
    --role "Virtual Machine Contributor" --scope "$scope" -o none
done
log "front pode desalocar ${VBT_PAID[*]} (timer instalado no bootstrap)"

log "front: $(vbt_front_public_ip). Próximo: scripts/cloud.sh setup, sync, bootstrap"
