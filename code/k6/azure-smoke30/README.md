# README para agentes: bateria Azure smoke × 30 (TCC ViralGraph)

## Contexto

TCC (PUC Minas, Sistemas de Informação) que compara duas arquiteturas backend sob carga de viralização:

- **sync**: PHP-FPM + Laravel + MySQL, com persistência síncrona linha a linha.
- **async**: Hyperf/Swoole + RabbitMQ + Neo4j, com fila e workers que gravam em lote.

Esta pasta (`code/k6/azure-smoke30/`) contém **30 repetições válidas por cenário e por arquitetura** (180 runs válidos e 1 inválido), rodadas na Azure entre 12/12/2026 às 15:52 UTC e 13/12/2026 às 04:20 UTC. É um experimento extra: a tabela atual do artigo vem de 3 a 4 rodadas locais.

Leia primeiro `code/docs/azure-smoke30.md`, que traz a documentação completa: máquinas, linha do tempo, incidentes, resultados, comparação com o artigo e custo.

## Conteúdo

| Caminho | O que é |
|---|---|
| `RESUMO-smoke30-20261213.txt` | tabela agregada: média ± desvio por cenário e arquitetura |
| `runs-smoke30.csv` | uma linha por run, com coluna `valido` (0 = excluído) |
| `agg-smoke30.py` | agregador; rode `python3 agg-smoke30.py` para regenerar o RESUMO |
| `runs/<tipo>-<arq>-smoke[-<cenário>]-<timestamp>/` | artefatos brutos de cada run |
| `runs/*/summary.json` | `--summary-export` do k6 |
| `runs/*/contagens.json` | só nos cenários viral: contagens no banco, aceitos e drenagem da fila |
| `suite-logs/*.index` | código de saída por passo: `timestamp<TAB>rc=<n><TAB>passo` |
| `front-prof/vmstat-smoke30.log` | `vmstat -t 15` do front (gerador de carga) durante a bateria |
| `front-prof/smoke30-{sync,async}.log` | progresso da suite por arquitetura |

## Nomes dos diretórios

- Prefixo `baseline-<arq>-smoke-<ts>`: cenário **busca de perfil** (GET `/usuarios/{id}`, só leitura).
- Prefixo `viral-<arq>-smoke-organic-<ts>`: cenário **viralização orgânica**.
- Prefixo `viral-<arq>-smoke-viral_peak-<ts>`: cenário **pico de viralização**.
- `<ts>` é o horário UTC de início do run.

## Métricas e campos

| Métrica | Campo |
|---|---|
| Vazão | `summary.json` → `metrics.http_reqs.rate` |
| p95 | `metrics.http_req_duration["p(95)"]`, em ms |
| Falhas | `metrics.http_req_failed.value`, uma fração de 0 a 1 |
| Pico da fila | `contagens.json` → `drenagem.pico_fila`; vale 0 no sync, que não tem fila |
| Drenagem | `drenagem.segundos_total`, em segundos desde o fim da carga até filas vazias e contagens estáveis |

## Cuidados ao interpretar

1. **rc=99** em todos os runs de busca significa só que o threshold `p(95)<500` do k6 falhou. As métricas são válidas.
2. **Run inválido:** `baseline-sync-smoke-20261212T201438Z`. O restore falhou porque o container api2 ficou unhealthy, e o run teve 100% de falha. Ele foi excluído (`valido=0`) e substituído por uma repetição extra.
3. **No pico viral, o p95 do sync é cerca de 30000 ms:** é o timeout das requisições, ou seja, o sistema saturou.
4. **No async, a latência mede só o aceite da requisição na fila**, não a gravação. Leia a latência junto com a drenagem.
5. **Sync e async rodaram em paralelo**, cada um em sua VM, com o k6 dos dois no mesmo front. O front não foi gargalo: CPU média de cerca de 6%, embora a RAM livre mínima tenha chegado a cerca de 30 MB.
6. **Hardware diferente do artigo:** as VMs são Azure D2as_v4, enquanto o artigo usou um notebook i5-1135G7. Compare direções e proporções, não valores absolutos.
7. **Não invente conclusões.** Diferenças em relação ao artigo estão listadas em `code/docs/azure-smoke30.md`. As explicações marcadas como "(inferido)" não foram verificadas.

## Fora do Git

`output.log` de cada run (~53 MB) e `suite-logs/*.log` (~55 MB) ficam só em `code/k6/results-azure/` (local, ignorado) e no front (`/opt/vbt/code/k6/results/`).
