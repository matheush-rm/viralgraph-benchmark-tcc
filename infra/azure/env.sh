# Configuração compartilhada por infra/azure/provision.sh e scripts/cloud.sh.
# Região: northcentralus é a permitida pela subscription que tem B2ats_v2 e B2pts_v2 (os tamanhos
# do benefício gratuito de estudante) e cota de vCPU livre (ver infra/README.md).
VBT_RG="${VBT_RG:-viralgraph-benchmark-tcc}"
VBT_LOCATION="${VBT_LOCATION:-northcentralus}"
VBT_VNET=vbt-vnet
VBT_SUBNET=vbt-subnet
VBT_PREFIX=10.42.0.0/24
VBT_USER=azureuser
VBT_REMOTE_DIR=/opt/vbt
VBT_IMAGE=Canonical:0001-com-ubuntu-server-jammy:22_04-lts-gen2:latest
VBT_IMAGE_ARM=Canonical:0001-com-ubuntu-server-jammy:22_04-lts-arm64:latest
VBT_SSH_PUBKEY="${VBT_SSH_PUBKEY:-$HOME/.ssh/id_ed25519.pub}"

# nome|tamanho|ip privado|disco GB|sku disco|arquitetura
# Front em B2pts_v2 (ARM, horas grátis livres) com disco P6 64 GB (benefício de 2 × P6).
# Alvos em B2ats_v2 (2 vCPU / 1 GiB): limites dos containers reduzidos em front.env, não 1:1
# com a execução local. A pauta-quente já consome as 750 h grátis de B2ats_v2 (assumed: cobram).
VBT_FRONT="vbt-front|Standard_B2pts_v2|10.42.0.4|64|Premium_LRS|arm64"
VBT_SYNC="vbt-sync|Standard_B2ats_v2|10.42.0.5|32|StandardSSD_LRS|amd64"
VBT_ASYNC="vbt-async|Standard_B2ats_v2|10.42.0.6|32|StandardSSD_LRS|amd64"
# VMs pagas: as únicas que scripts/cloud.sh liga/desliga.
VBT_PAID=(vbt-sync vbt-async)
# Rede de segurança: o timer do front desaloca as pagas às 06:00 UTC (03:00 em Brasília).

vbt_field() { local IFS='|'; read -r -a f <<<"$1"; echo "${f[$2]}"; }
vbt_ip_of() { case "$1" in front) vbt_field "$VBT_FRONT" 2 ;; sync) vbt_field "$VBT_SYNC" 2 ;; async) vbt_field "$VBT_ASYNC" 2 ;; esac; }
vbt_front_public_ip() {
  az vm show -d -g "$VBT_RG" -n vbt-front --query publicIps -o tsv
}
