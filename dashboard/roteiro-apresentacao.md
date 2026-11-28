# Roteiro da apresentação (15 min)

Uma página do `site-tcc.pdf` por linha. Público leigo: falar o técnico só quando necessário. Números do artigo (`artigo/textos.tex`).

| # | Slide | Tempo | Pontos de fala |
| --- | --- | --- | --- |
| 1 | Capa | 0:15 | Título, autores, orientador. |
| 2 | Contexto | 1:00 | Post de celebridade chega a 5.000 seguidores = 5.000 registros salvos. Cada compartilhamento repete. Pico depende de *quem* publica. |
| 3 | Problema e objetivo | 0:50 | Pergunta. Objetivo: comparar duas arquiteturas inteiras sob o mesmo pico (não cada tecnologia isolada). |
| 4 | Quem posta | 1:15 | Rede = grafo (ponto = pessoa, linha = quem segue quem). Grau de saída = alcance potencial. Mesmo post: celebridade alcança 92, pessoa comum 5 (rede ilustrativa de 260 pessoas). Efeito manada concentra tudo no tempo. |
| 5 | Arquiteturas | 1:15 | Síncrona: Laravel/PHP-FPM + MySQL, grava tudo antes de responder. Com fila: Hyperf/Swoole + RabbitMQ + workers em lotes de 50 → Neo4j. Mesmo teto de recursos. |
| 6 | Trabalhos relacionados | 0:50 | Três estudos e o que falta em cada um. Lacuna: nenhum usa a topologia de cascata como estímulo controlado para comparar síncrona × eventos. |
| 7 | Metodologia | 0:35 | Quantitativa, aplicada, explicativa, experimental. Cinco etapas. |
| 8 | Rede de teste | 0:50 | 10.020 pessoas fictícias. Eixo vertical = seguidores. 20 celebridades (2.150–5.000) × 10.000 comuns (até 30). Assimetria controlada de propósito. |
| 9 | Como testamos | 1:00 | Três cenários. k6 simula usuários; Prometheus/Grafana (+ cAdvisor, OpenTelemetry) medem. Cada rodada: restaura banco, aquece, carga, espera fila esvaziar, conta o gravado. 3–4 repetições. |
| 10 | Simulação | 0:50 | **Ilustração, não medição.** Eixo x = tempo; faixa cinza = chegando pedidos. Síncrona: espera sobe até 30 s (pessoa desiste). Com fila: resposta rápida, trabalho acumula e esvazia depois. |
| 11 | Resultados | 1:30 | Perfil e orgânica: síncrona atende mais por segundo (56,2 × 36,5; 37,0 × 20,9). Pico: inverte (5,2 × 21,4); espera da síncrona ≈ 30 s (limite). Tempo de espera = p95: 95% dos pedidos esperam até esse valor. |
| 12 | Pico em números | 1:00 | Erros 6,84% × 0% (síncrona: tempo esgotado). Feeds gravados ≈ 77 mil × 630–710 mil (8–9×). Custo: fila leva ~386 s (~6 min) para esvaziar, síncrona 57 s. |
| 13 | Conclusão | 0:50 | Nenhuma é melhor sempre; depende do grau de saída de quem inicia a publicação. |
| 14 | Limitações e futuros | 0:40 | Uma máquina, rodadas curtas (40–66 s), "pronto" diferente (síncrona já gravou; fila só recebeu). Feed híbrido, autoescala de workers, nuvem. |
| 15 | Encerramento | — | Perguntas. |

Total: ~14:30.

Possíveis perguntas da banca (conteúdo removido dos slides):

- Falhas medidas de forma diferente: síncrona = timeout 30 s; com fila = consultas ao Neo4j acima de 10 s recusadas.
- Hardware: Intel Core i5-1135G7, 30 GiB; 1,50 CPU / 3.000 MiB por arquitetura.
