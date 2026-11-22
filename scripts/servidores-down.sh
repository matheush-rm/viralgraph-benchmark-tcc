#!/usr/bin/env bash
# Apaga vbt-sync e vbt-async por inteiro (VM, disco, NIC, IP): parados, não cobram nada.
# Fica só o vbt-front (painel). Snapshots são guardados no front antes. Ver infra/README.md.
exec "$(dirname "${BASH_SOURCE[0]}")/cloud.sh" destroy
