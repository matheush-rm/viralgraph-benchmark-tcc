#!/usr/bin/env bash
# Roda no vbt-front (timer systemd): desaloca as VMs pagas se nenhum k6 estiver rodando.
# Substitui o auto-shutdown da Azure, indisponível em chilecentral. Usa a managed identity do
# front (papel Virtual Machine Contributor só nas VMs pagas) via IMDS + REST do ARM.
set -euo pipefail
. /opt/vbt/infra/azure/env.sh
if pgrep -x k6 >/dev/null; then echo "k6 em execução; nada a fazer"; exit 0; fi
imds=http://169.254.169.254/metadata
sub="$(curl -fsS -H Metadata:true "$imds/instance/compute/subscriptionId?api-version=2021-02-01&format=text")"
token="$(curl -fsS -H Metadata:true "$imds/identity/oauth2/token?api-version=2018-02-01&resource=https://management.azure.com/" | jq -r .access_token)"
for vm in "${VBT_PAID[@]}"; do
  curl -fsS -X POST -H "Authorization: Bearer $token" -H 'Content-Length: 0' \
    "https://management.azure.com/subscriptions/$sub/resourceGroups/$VBT_RG/providers/Microsoft.Compute/virtualMachines/$vm/deallocate?api-version=2024-07-01" \
    -o /dev/null && echo "deallocate pedido: $vm"
done
