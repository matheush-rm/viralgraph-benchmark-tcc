# Execução na Azure (experimento extra)

Reproduz a bateria de `code/docs/viralizacao.md` e `code/docs/baseline-user-lookup.md` em VMs dedicadas, uma por arquitetura. É um **experimento extra**: os resultados locais usados no artigo continuam valendo, e os da nuvem ficam em `code/k6/results-azure/` (ignorado pelo Git).

## Topologia

Região `northcentralus`, grupo de recursos `viralgraph-benchmark-tcc`, VNet `10.42.0.0/24`.

| VM | Tamanho | IP privado | IP público | Papel |
|---|---|---|---|---|
| `vbt-front` | B2pts_v2 (2 vCPU ARM burstable, 1 GiB + 2 GB de swap) | 10.42.0.4 | fixo, SSH só do IP de quem provisionou | painel, k6, Prometheus/Grafana/cAdvisor, cloudflared, jump host |
| `vbt-sync` | D2as_v4 (2 vCPU, 8 GB, sem burst) | 10.42.0.5 | só de saída, enquanto ligada | Laravel + MySQL |
| `vbt-async` | D2as_v4 | 10.42.0.6 | só de saída, enquanto ligada | Hyperf + RabbitMQ + Neo4j |

Bateria de 30 repetições (smoke) documentada em `code/docs/azure-smoke30.md`.

Os limites de CPU e memória de cada stack são os mesmos da execução local (1,5 CPU / ~3 GB, definidos nos `compose*.yaml`).

Por que essa configuração:

- **Região.** A cota regional de vCPU da subscription é 6, e VM desalocada continua contando. Em `northcentralus` ela fecha exatamente: front B2pts_v2 (2) + 2 alvos D2as_v4 (4); a família DASv4 permite 4 vCPU (conferido em 12/12/2026).
- **Alvos D2as_v4, não série B.** As VMs B são burstable: os créditos de CPU acabam sob carga contínua e o throttling distorce a medição. A cota da família DASv5 é 0; a DASv4 permite 4 vCPU.
- **Saída de rede.** VNets novas da Azure não têm acesso de saída padrão. `cloud.sh up` anexa um IP público temporário a cada alvo (US$ 0,005/h), necessário para o build e o pull das imagens; `down` remove esse IP. A entrada continua bloqueada pelo `vbt-target-nsg` (só VNet).

## Como funciona

O `scripts/viral.sh` roda **no front**:

- a carga (k6) e as sondas (`/metricas`, RabbitMQ) vão para os IPs privados (`SYNC_HOST`, `ASYNC_HOST`);
- os comandos docker vão ao daemon de cada alvo via `SYNC_DOCKER_HOST` e `ASYNC_DOCKER_HOST` (`ssh://`);
- os valores ficam em `infra/azure/front.env`.

Repo e dataset ficam em `/opt/vbt` nas 3 VMs, no mesmo caminho, para que os bind mounts resolvam no host remoto. Sem essas variáveis, o `viral.sh` se comporta como antes (tudo em `127.0.0.1`).

O painel (`dashboard/server.mjs`, serviço `vbt-dashboard`) escuta só em `127.0.0.1:8765`. Ele é publicado pelo Cloudflare Tunnel em `https://viralgraph-benchmark-tcc.matheushrm.dev`, sem nenhuma porta HTTP aberta na VM.

O painel é **público, inclusive o `/lab`**. O servidor só aceita um run por vez (409 se houver outro em andamento) e valida arquitetura, modo e cenário por lista fixa, com VUs limitados a 600 (maior degrau do estudo, protege o front de 1 GiB). Mesmo assim, qualquer visitante pode disparar um run (o restore apaga o estado do banco) ou abortar o run em andamento. Para exigir login no `/lab` e em `/api`, rode o setup com `ACCESS_EMAILS`.

## Uso

```bash
# Uma vez
./infra/azure/provision.sh          # RG, rede, NSGs, VMs, identidade do front
./scripts/cloud.sh up               # alvos precisam estar ligados para o setup
./scripts/cloud.sh setup            # Docker, k6 v2.3.0, Node 24, swap
./scripts/cloud.sh sync             # repo + dataset (sem snapshots) local -> front -> alvos
./scripts/cloud.sh bootstrap        # vendor, snapshots, cAdvisor, observabilidade, painel, timer
./infra/cloudflare/setup.sh        # tunnel, DNS, cloudflared (requer `nvm use 24`); ACCESS_EMAILS="a@x" adiciona login

# A cada sessão de experimentos (alvos existem só enquanto há teste)
./scripts/servidores-up.sh          # recria vbt-sync/vbt-async e prepara (~15 min; snapshot vem do front)
#   pelo painel: https://viralgraph-benchmark-tcc.matheushrm.dev/lab
#   ou no terminal: ./scripts/cloud.sh run viral-tcc-all VIRAL_ARCH=sync
./scripts/cloud.sh pull             # resultados -> code/k6/results-azure/
./scripts/servidores-down.sh        # apaga vbt-sync/vbt-async por inteiro (VM, disco, NIC, IP): custo zero

# Pausa curta entre testes (mantém discos, ~US$ 3,36/mês cada): cloud.sh down / cloud.sh up
./scripts/cloud.sh status
```

`bootstrap` e `run` executam no front destacados (`nohup`, log em `dashboard/runs/job-*.log`): uma queda do SSH local não interrompe o job.

Depois de mudar o código localmente, rode `./scripts/cloud.sh sync` de novo. O `restore` de cada execução já faz `up --build` nos alvos.

## Custos (preços de varejo de chilecentral, nov/2026)

| Item | Custo |
|---|---|
| `vbt-sync` + `vbt-async` ligadas | 2 × US$ 0,121/h (compute) + 2 × US$ 0,005/h (IP de saída) |
| Discos dos alvos (StandardSSD E4, 32 GB) | ~US$ 3,36/mês cada enquanto existem; `servidores-down.sh` apaga |
| `vbt-front` (B2pts_v2) | free tier (750 h/mês de B2pts_v2) ⚠️ assumed, ver limitações |
| Disco do front (Premium P6, 64 GB) | benefício de 2 × P6 do free tier (assumed, conforme `infra/azure/env.sh`) |

Rede de segurança: o timer `vbt-auto-deallocate` do front desaloca as VMs pagas todo dia às 06:00 UTC (03:00 em Brasília) se nenhum k6 estiver rodando. Ele usa a managed identity do front, com papel *Virtual Machine Contributor* apenas nas duas VMs pagas. O timer só é instalado com `AUTO_DEALLOCATE=1` (ficou desligado na bateria de 12/12/2026). O timer não remove os IPs de saída; o `cloud.sh status` avisa se algum ficou.

## Limitações

- ⚠️ Assumed: o front usa B2pts_v2 porque as 750 h/mês grátis de B2ats_v2 já são consumidas pela `pauta-quente` (B2ats_v2, ligada 24/7). Não verificado se as horas de B2pts_v2 estão livres.
- O front gera a carga e é burstable com 1 GiB. Se ele saturar, o gerador vira o gargalo e afeta as duas arquiteturas. O job `host` do Prometheus registra a CPU e a memória da máquina inteira das 3 VMs (`vm=vbt-front`); confira antes de usar uma execução.
- Disco StandardSSD (E4, até 500 IOPS) é bem mais lento que o NVMe local. Observado no bootstrap: o seed do MySQL levou 2102 s com pressão de I/O em ~60% (`/proc/pressure/io`), contra 79 s do import offline do Neo4j, o que pesa mais na persistência linha a linha do MySQL. Os resultados da nuvem não se comparam em valor absoluto com os locais.
- Tracing (Jaeger) fica fora por padrão (`OBS_SERVICES`), por causa da memória do front. Para uma rodada de evidência, suba o Jaeger no front e use `OTEL_EXPORTER_OTLP_ENDPOINT=http://10.42.0.4:4318`.
