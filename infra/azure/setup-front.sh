#!/usr/bin/env bash
# Setup idempotente do vbt-front, via scripts/cloud.sh bootstrap: Docker, k6 (mesma versao das
# execucoes locais), Node 24, swap de 2 GB (1 GiB de RAM) e limites para 600 VUs.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
K6_VERSION=v2.3.0
sudo apt-get update -qq
sudo apt-get install -y -qq ca-certificates curl jq bc rsync make python3 >/dev/null
command -v docker >/dev/null || curl -fsSL https://get.docker.com | sudo sh
sudo usermod -aG docker "$USER"
sudo install -d -o "$USER" -g "$USER" /opt/vbt
if ! k6 version 2>/dev/null | grep -q "$K6_VERSION"; then
  arch="$(dpkg --print-architecture)"  # amd64 ou arm64 (front em B2pts_v2)
  curl -fsSL "https://github.com/grafana/k6/releases/download/$K6_VERSION/k6-$K6_VERSION-linux-$arch.tar.gz" | tar -xz -C /tmp
  sudo install "/tmp/k6-$K6_VERSION-linux-$arch/k6" /usr/local/bin/k6
fi
if ! node --version 2>/dev/null | grep -q '^v24'; then
  curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash - >/dev/null
  sudo apt-get install -y -qq nodejs >/dev/null
fi
if [ ! -f /swapfile ]; then
  sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile >/dev/null
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab >/dev/null
fi
sudo swapon /swapfile 2>/dev/null || true
printf '* soft nofile 65535\n* hard nofile 65535\n' | sudo tee /etc/security/limits.d/k6.conf >/dev/null
printf 'net.ipv4.ip_local_port_range=1024 65000\nnet.ipv4.tcp_tw_reuse=1\n' | sudo tee /etc/sysctl.d/90-k6.conf >/dev/null
sudo sysctl -q --system
