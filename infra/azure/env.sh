# Configuração compartilhada por infra/azure/provision.sh e scripts/cloud.sh.
# Região: southafricanorth está com a cota regional de vCPU cheia; chilecentral tem cota livre
# e as SKUs abaixo disponíveis (ver infra/README.md).
VBT_RG="${VBT_RG:-viralgraph-benchmark-tcc}"
VBT_LOCATION="${VBT_LOCATION:-chilecentral}"
VBT_VNET=vbt-vnet
VBT_SUBNET=vbt-subnet
VBT_PREFIX=10.42.0.0/24
VBT_USER=azureuser
VBT_REMOTE_DIR=/opt/vbt
VBT_IMAGE=Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest
VBT_SSH_PUBKEY="${VBT_SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}"

# nome|tamanho|ip privado|disco GB|sku disco
VBT_FRONT="vbt-front|Standard_B2ats_v2|10.42.0.4|64|Premium_LRS"
VBT_SYNC="vbt-sync|Standard_D2as_v4|10.42.0.5|32|StandardSSD_LRS"
VBT_ASYNC="vbt-async|Standard_D2as_v4|10.42.0.6|32|StandardSSD_LRS"
# VMs pagas: as únicas que scripts/cloud.sh liga/desliga.
VBT_PAID=(vbt-sync vbt-async)
# Rede de segurança: o timer do front desaloca as pagas às 06:00 UTC (03:00 em Brasília).

vbt_field() { local IFS='|'; read -r -a f <<<"$1"; echo "${f[$2]}"; }
vbt_ip_of() { case "$1" in front) vbt_field "$VBT_FRONT" 2 ;; sync) vbt_field "$VBT_SYNC" 2 ;; async) vbt_field "$VBT_ASYNC" 2 ;; esac; }
vbt_front_public_ip() {
  az vm show -d -g "$VBT_RG" -n vbt-front --query publicIps -o tsv
}
