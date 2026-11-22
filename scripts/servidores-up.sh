#!/usr/bin/env bash
# Recria vbt-sync e vbt-async e deixa prontos para rodar (~15 min: VM, Docker, build, snapshot do
# front). Ao terminar os testes: scripts/servidores-down.sh. Ver infra/README.md.
exec "$(dirname "${BASH_SOURCE[0]}")/cloud.sh" create
