# Bateria Azure: 30 repetições (MODE=smoke), 12–13/12/2026

Experimento extra na nuvem (ver `infra/README.md`). Repete na Azure, com 30 repetições, os mesmos três cenários e o mesmo modo usados na tabela de resultados do artigo. Resultados versionados em `code/k6/azure-smoke30/` (summary.json, contagens.json, índices da suite, vmstat, CSV, agregador; ver README da pasta). Logs completos do k6 só em `code/k6/results-azure/` (ignorado pelo Git).

## O que foi rodado

- Script: `scripts/run_tcc_suite.sh` (bateria oficial), `MODE=smoke`, `REPS=30`, OpenTelemetry desligado (`OTEL_SDK_DISABLED=true`, amostragem 0).
- Cenários: `baseline` (busca de perfil, `code/k6/baseline_user_lookup.js`), `organic` e `viral_peak` (`code/k6/viral.js`). Durações do MODE=smoke em `code/k6/viral.js` (`ORGANIC_STAGES.smoke`, `VIRAL_PEAK_STAGES.smoke`) e `baseline_user_lookup.js`: ~40 s, 40 s e 55 s de carga.
- Por que smoke e não tcc: a tabela do artigo (`artigo/textos.tex`, seção de resultados) usa rodadas de 40 a 66 s, que correspondem ao MODE=smoke. (inferido a partir da duração; o artigo não nomeia o modo.)
- Cada repetição: restore do snapshot limpo (`viral.sh restore`), aquecimento só de leitura (cenários viral), carga k6, espera da drenagem (filas vazias e contagens estáveis, timeout 900 s), contagem direta no banco (`contagens.json`).
- Sync e async rodaram **em paralelo**, cada um na sua VM, com k6 de ambos no mesmo front.

## Máquinas

Região `northcentralus`, grupo `viralgraph-benchmark-tcc`, Ubuntu 22.04 (kernel 6.8 azure), Docker 29.10.

| VM | Tamanho | vCPU / RAM | Disco | Papel |
|---|---|---|---|---|
| vbt-front | Standard_B2pts_v2 (ARM, burstable) | 2 / 1 GiB + 2 GiB swap | 64 GB Premium SSD | k6 v2.3.0, Prometheus/Grafana, painel |
| vbt-sync | Standard_D2as_v4 (AMD, sem burst) | 2 / 8 GB | 32 GB Standard SSD | Laravel + MySQL 8.0 (`backends/laravel-sync/compose.benchmark.yaml`) |
| vbt-async | Standard_D2as_v4 | 2 / 8 GB | 32 GB Standard SSD | Hyperf + RabbitMQ 4.1.8 + Neo4j 5.26.32 (`backends/hyperf-async/compose*.yaml`) |

- Limites de CPU/memória dos containers: os mesmos da execução local (defaults dos `compose*.yaml`, ~1,5 CPU por stack). Os limites reduzidos que existiam em `infra/azure/front.env` para alvos de 1 GiB foram removidos.
- Antes desta bateria, os alvos eram B2ats_v2 (burstable, 1 GiB), inadequados (throttling por crédito de CPU, stacks não cabiam na RAM). Foram apagados e recriados em D2as_v4.
- Cota: regional 6 vCPU = front 2 + 2 alvos × 2; família DASv4 = 4 vCPU. Não cabe alvo maior sem aumento de cota.

## Linha do tempo (UTC)

| Evento | Horário |
|---|---|
| Alvos D2as_v4 criados | 12/12 15:17 |
| Smoke de validação (1 rep, paralelo) | 15:27 – 15:50 |
| Início da bateria (sync / async) | 15:52 / 15:54 |
| Fim do sync (30 reps) | 22:45 (~6 h 53 min, ~13,8 min/rep) |
| Repetição extra baseline sync | 13/12 00:18 – 00:20 |
| Fim do async (30 reps) | 13/12 04:20 (~12 h 25 min, ~24,8 min/rep) |

O async é mais lento por repetição por causa da drenagem da fila no `viral_peak` (~530 s).

## Incidentes

- **Run inválido (sync, baseline, rep 20, 20:14 UTC):** o restore falhou (`container tcc-viral-sync-api2-1 is unhealthy`, rc=1) e a suite seguiu para a carga; 100% de falhas (`connection refused`). Excluído; substituído por 1 repetição extra (`suite-smoke-20261213T001801Z`). O agregador descarta runs com 100% de falha.
- **rc=99 na busca (todas as 60 reps):** o k6 retorna 99 quando thresholds falham (`p(95)<500`). Não é erro de execução; métricas gravadas normalmente.
- **Espelho parado 19:45–22:36 UTC:** o IP local mudou e o NSG bloqueou o SSH. Só a cópia parou; os testes no front seguiram. Regra `ssh-admin` do `vbt-front-nsg` atualizada.

## Gargalo do front

`vmstat` a cada 15 s durante a bateria (`front-prof/vmstat-smoke30.log`): CPU média ~6%, 4 de 3008 amostras ≥ 80%; RAM livre mínima ~30 MB (uso de swap, sem OOM). O front não limitou a carga (inferido pelas métricas de CPU).

## Resultados (média ± desvio-padrão amostral, n = 30 por grupo)

| Cenário | Arq. | Vazão (req/s) | p95 (ms) | Falhas (%) | Pico da fila | Drenagem (s) |
|---|---|---|---|---|---|---|
| Busca | sync | 140,7 ± 5,3 | 793 ± 112 | 0 | n.a. | n.a. |
| Busca | async | 127,5 ± 4,1 | 1413 ± 65 | 0 | n.a. | n.a. |
| Orgânico | sync | 48,1 ± 1,6 | 1649 ± 93 | 0 | 0 | 11,6 ± 1,5 |
| Orgânico | async | 38,7 ± 3,1 | 1698 ± 210 | 0 | 575 ± 52 | 33,6 ± 3,5 |
| Pico viral | sync | 4,1 ± 0,3 | 30000 (timeout) | 11,5 ± 1,4 | 0 | 244 ± 39 |
| Pico viral | async | 32,5 ± 1,7 | 1766 ± 211 | 0 | 761 ± 47 | 531 ± 44 |

Fonte: `summary.json` (k6: `http_reqs.rate`, `http_req_duration.p(95)`, `http_req_failed.value`) e `contagens.json` (`drenagem.pico_fila`, `drenagem.segundos_total`) de cada run. Agregador: `code/k6/azure-smoke30/agg-smoke30.py`.

## Comparação com o artigo (local, 3–4 rodadas)

- Mesma direção nos três cenários: sync à frente em busca e orgânico; no pico, sync colapsa (p95 no timeout, falhas) e async sustenta ~8× mais vazão, sem falhas, com drenagem longa.
- Divergências: vazão absoluta maior (hardware diferente); p95 do orgânico quase empatado (artigo: 2147 vs 3584 ms); falhas do sync no pico maiores (11,5% vs 6,8%); drenagens maiores (sync 244 vs 57 s; async 531 vs 386 s); desvios muito menores.
- Drenagem do sync no pico (~244 s): sem fila; é a espera até as contagens no banco estabilizarem, provavelmente por requisições que estouraram o timeout de 30 s e continuaram gravando (inferido, não verificado).

## Custo (estimado)

A API de consumo do Azure for Students não expõe custo. Estimativa por horas × preço de tabela (assumed ~US$ 0,096/h por D2as_v4): ~US$ 2,60 no total (2 alvos ~25 h somadas + IPs de saída + discos). Front no free tier (assumed).
