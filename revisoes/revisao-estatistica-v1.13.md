# Revisão estatística — artigo v1.12 → v1.13

Recalculado com `code/k6/azure-smoke30/analise-estatistica.py` sobre `code/k6/azure-smoke30/runs/`
(181 execuções; 180 analisadas; 1 descartada: `baseline-sync-smoke-20261212T201438Z`, restore com
`api2` unhealthy, 100% connection refused, substituída por `...20261213T001859Z`). Saída completa:
`analise-estatistica.txt` e `analise-estatistica.json`. O script reproduz exatamente a Tabela 3 da
v1.12 com a definição antiga (bloco "Reprodução da v1.12"), o que valida o pipeline.

PDF: `artigo-v1.13.pdf`, 15 páginas.

## Achado que muda definições (decisão sua)

Na composição orientada a eventos, o k6 roda um segundo cenário, `queue` (sonda GET no endpoint
Prometheus do RabbitMQ, 1 VU, `sleep(1)`), com duração fixa de 50 s (orgânica) e 55 s (pico).
Consequências nos números da v1.12:

1. As requisições da sonda entravam em `http_reqs` e `http_req_failed` (≈2% do total). Agora a
   vazão, a vazão efetiva e as falhas usam só `http_req_failed{scenario:traffic}`.
2. Na viralização orgânica, a carga dura 40 s, mas a execução do k6 na orientada a eventos durou
   50,6 ± 0,3 s (síncrona: 41,1 ± 0,3 s). `http_reqs.rate` divide pela duração total, então a vazão
   bruta da orientada a eventos nesse cenário fica subestimada. Sobre a duração nominal de 40 s, a
   diferença cai para −1,41 req/s, IC [−2,94; 0,13], p = 0,072 (não significativa). O instante real
   de término do cenário `traffic` não está nos arquivos → `% TODO(dados)` na Tabela 2.
3. Os percentis globais da orientada a eventos incluem a sonda (rápida). O summary não traz
   percentis por cenário → mesmo `% TODO(dados)`. O efeito estimado é pequeno (o p95 global equivale
   a cerca do p94,9 da carga), mas não pode ser medido.

A vazão efetiva não sofre o problema 2, porque a drenagem é medida a partir do fim da execução do
k6: o denominador é o tempo de parede do início da carga até as contagens estáveis.

No texto, a conclusão "síncrona superior na orgânica" passou a se apoiar na vazão efetiva
(37,5 × 22,8 req/s), e a vazão bruta ganhou ressalva (Seção 6.2, nota b da Tabela 2, Seção 7).
Para eliminar a ressalva, a correção é no gerador: dar à sonda a mesma duração da carga ou exportar
métricas por cenário. Isso exigiria uma nova bateria.

## Suas estimativas de sanidade × dados brutos

| Item | Sua estimativa | Dados brutos | Motivo da diferença |
|---|---|---|---|
| Requisições, síncrona, pico (total) | ≈ 6.800 | **9.345** | a execução dura 76,6 ± 4,9 s (o k6 espera as requisições presas até 30 s), não 55 s |
| Requisições por execução, síncrona, pico | ≈ 225 | **311,5 ± 7,3** | mesmo motivo |
| Falhas, síncrona, pico | 11,5% [10,8; 12,3] | **11,47% (1.072/9.345) [10,84; 12,13]** Wilson | confere |
| Vazão efetiva, busca | 140,7 × 127,5 | **140,67 × 127,49** | confere |
| Vazão efetiva, orgânica | 37,3 × 21,0 | **37,52 × 22,79** | duração real e exclusão da sonda |
| Vazão efetiva, pico | 0,67 × 3,05 | **0,88 × 3,03** | duração real da síncrona (76,6 s) |
| Razão no pico (efetiva) | ≈ 4,6× | **3,4×** (bruta: 7,8×) | idem |
| Holm: significativos < 0,003; p = 0,246 continua n.s. | — | **confirmado**: todos os ajustados < 10⁻¹⁴; orgânica p95 p_Holm = 0,246 | — |

## Valores antigos × novos

| Estatística | v1.12 | v1.13 |
|---|---|---|
| Vazão, orgânica, Ev. | 38,7 ± 3,1 | 37,9 ± 3,1 (sem sonda) |
| Vazão, pico, Ev. | 32,5 ± 1,7 | 31,9 ± 1,7 (sem sonda) |
| Falhas, pico, Ev. | "< 0,01%" | 1/53.257 = 0,002% [0,0003; 0,011] |
| Falhas, orgânica, Sínc. | 0,0 ± 0,0 | 0,01 ± 0,02 (4/59.269) |
| Pico da fila, Sínc. (orgânica, pico) | 0,0 ± 0,0 | n.a. |
| Coluna "Drenagem" | Drenagem (s) | Estabilização (s), mesmos valores |
| Welch vazão orgânica: dif.; IC; t (gl); d | −9,40; [−10,68; −8,13]; −14,88 (44,2); −3,84 | −10,14; [−11,41; −8,87]; −16,03 (44,1); −4,14 |
| Welch vazão pico | +28,44; [27,80; 29,08]; 90,48 (30,6); 23,36 | +27,80; [27,16; 28,44]; 89,20 (30,6); 23,03 |
| Welch p95 pico | −28.233,93; t = −734,54; d = −189,66 | **removido** (censurado) |
| Welch vazão busca e p95 busca/orgânica | — | inalterados |
| Novo: vazão efetiva orgânica | — | −14,72 [−15,64; −13,81]; t = −32,28 (56,0); d = −8,34 |
| Novo: vazão efetiva pico | — | +2,15 [2,07; 2,24]; t = 50,54 (56,6); d = 13,05 |
| Novo: diferença de falhas no pico | — | −11,47 p.p. [−12,13; −10,84] Newcombe; Fisher p < 10⁻³⁰⁰ (qui² Yates = 6.201) |
| Novo: Mann-Whitney | — | p < 0,001 em todas, exceto p95 orgânica p = 0,212 |
| Novo: p50 / p99 | — | na Tabela 2; p99 da síncrona no pico também censurado (30/30) |
| Novo: Shapiro-Wilk | — | rejeita (p < 0,05) em 5/15: p95 busca Sínc. e Ev., p95 pico Ev., vazão pico Sínc., vazão efetiva pico Sínc. |
| Novo: IC t das 30 proporções, pico Sínc. | — | 11,48% [10,94; 12,01] (sensibilidade à independência entre requisições) |
| Novo: persistência após a carga, pico Sínc. | — | 77,2 ± 3,9% das entradas de feed após o fim da carga; +8,0 posts e +15,1 shares além dos aceitos |

Família de Holm (8 testes): vazão ×3, p95 ×2, vazão efetiva ×2, Fisher ×1. A vazão efetiva da
busca não foi testada à parte porque é idêntica à vazão (0 falhas, sem drenagem).

## Changelog por seção

- **Resumo/Abstract**: 32,5 → 31,9 req/s; "< 0,01%" → "uma falha em 53.257"; acrescentada a vazão efetiva 3,4× com Welch.
- **Preâmbulo**: `pgfplots` com as bibliotecas `statistics` e `groupplots` (nenhuma alteração de layout).
- **2.6**: definição do tempo até a estabilização das contagens, válida para as duas composições.
- **4.1**: "comparadas por testes de hipótese".
- **4.2**: Figura 2 (fluxograma) removida; as etapas ficaram em uma frase. As figuras foram renumeradas.
- **4.4**: execuções descartadas (1 de 181, motivo); definição da vazão efetiva e da razão de incluí-la; Welch com justificativa (razão entre variâncias até 36,6); Shapiro-Wilk; Mann-Whitney; regra de censura; Wilson, Fisher e Newcombe; Holm. Tarefa G: dimensionamento pelo ambiente e contraste de centralidade. O trecho sobre rastreamento foi retirado daqui porque já está em 2.6 e 7.
- **5.1**: retirada a repetição "milhares × poucas dezenas" (agora em 4.4).
- **5.3**: chamada ao Quadro 1; retirada a repetição das "180 execuções válidas"; menção à sonda de fila.
- **6**: Tabela 2 em dois painéis (vazão, vazão efetiva, falhas, fila e estabilização; requisições por execução, p50, p95 e p99), com notas (a) de censura e (b) da sonda. Tabela 3 com colunas de método, p de Holm e p de Mann-Whitney, sem a linha do p95 no pico e com as linhas de Wilson e Fisher. Nova Figura 2 com boxplots em escala log (pgfplots, tons de cinza, 30 pontos por grupo; o painel b exclui o grupo censurado).
- **6.1–6.4**: texto reescrito com os novos números; 6.2 traz a ressalva da sonda; 6.3 explica a estabilização da síncrona (gravação após o tempo limite, enfileiramento implícito); a 6.4 foi enxugada e as limitações foram movidas para a 7.
- **7**: "lentidão extrema" substituída por números; nenhuma conclusão depende do p95 censurado; limitação (c) da Tarefa G; limitação da sonda.

## `% TODO(dados)` e pendências

1. `% TODO(dados)` na Tabela 2 (textos.tex): faltam os percentis e a duração restritos ao cenário `traffic` da orientada a eventos.
2. `% Pendente` em 4.4: os métodos estatísticos estão sem citação. Pelo AGENTS.md, a fonte precisa
   ser pesquisada e registrada em `citations.md`, e as fontes clássicas (Welch, 1947; Wilson, 1927;
   Holm, 1979; Newcombe, 1998) violam o limite de publicação a partir de 2021. É preciso decidir
   entre abrir exceção para métodos clássicos ou usar um manual recente. Não inventei referências.
3. Observação lateral, fora do escopo: na orientada a eventos, os shares persistidos ficaram
   8,7 ± 3,7 (orgânica) e 9,9 ± 2,5 (pico) abaixo dos aceitos. Provavelmente é a deduplicação, mas
   não verifiquei.
4. Restou um `Overfull \hbox` de 1,4 pt na célula "Viralização orgânica" da Tabela 3, sem efeito visível.
