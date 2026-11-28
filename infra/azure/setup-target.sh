#!/usr/bin/env bash
# Setup idempotente dos alvos (vbt-sync, vbt-async), via scripts/cloud.sh bootstrap.
# So Docker e utilitarios; os comandos docker chegam do front via DOCKER_HOST=ssh://.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
sudo apt-get update -qq
sudo apt-get install -y -qq ca-certificates curl jq rsync >/dev/null
command -v docker >/dev/null || curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"
sudo install -d -o "$USER" -g "$USER" /opt/vbt
# 1 GiB de RAM (B2ats_v2): swap de 2 GB para o host não matar containers por OOM.
if [ ! -f /swapfile ]; then
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile >/dev/null
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi
sudo swapon /swapfile 2>/dev/null || true
# compose via ssh abre varias sessoes em paralelo.
if ! grep -q '^MaxSessions 64' /etc/ssh/sshd_config; then
  echo 'MaxSessions 64' | sudo tee -a /etc/ssh/sshd_config >/dev/null
  sudo systemctl restart ssh
fi
