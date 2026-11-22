# Roteiro da apresentação (15–20 min)

Uma página do `site-tcc.pdf` por linha. Tempo alvo: ~17 min, com folga para 15 ou 20. Números e afirmações vêm do artigo (`artigo/textos.tex`).

| # | Slide | Tempo | Pontos de fala |
| --- | --- | --- | --- |
| 1 | Capa | 0:30 | Título, autores, orientador. |
| 2 | Contexto | 1:00 | Conteúdo se espalha por compartilhamentos. Feed materializado: 1 post de celebridade = 5.000 gravações. Cada onda repete. Pico depende de *quem* publica. |
| 3 | Problema | 0:45 | Pergunta de pesquisa. Três eixos: grafo, viralização, medição. |
| 4 | Objetivos | 0:45 | Geral + 5 específicos. Compara composição inteira, não cada tecnologia isolada. |
| 5 | Grafos e cascatas | 1:15 | Grafo dirigido, grau de saída = alcance potencial (não influência). Cascata: profundidade e largura (apontar no desenho). Efeito manada concentra eventos no tempo. |
| 6 | Duas arquiteturas | 1:15 | Síncrona: Laravel/PHP-FPM + MySQL, grava tudo na transação e só então responde. Com fila: Hyperf/Swoole + RabbitMQ + workers em lotes de 50 → Neo4j. Mesmo teto: 1,50 CPU / 3.000 MiB. |
| 7 | Observabilidade | 1:00 | Vazão, falhas, backlog, drenagem. p95: por que olhar a cauda e não a média. Ferramentas. |
| 8 | Trabalhos relacionados | 1:00 | Três estudos e a diferença de cada um. Lacuna: topologia de cascata como estímulo controlado para comparar as duas arquiteturas. |
| 9 | Metodologia | 0:45 | Quantitativa, aplicada, explicativa, experimental. Cinco etapas. |
| 10 | Rede de teste | 1:00 | 10.020 usuários sintéticos. Mediana 4 seguidores; 20 celebridades com 2.150–5.000. Assimetria vira variável controlada. |
| 11 | Cascata | 0:45 | Mesmo post: celebridade × pessoa comum. Diferença no número de registros a gravar. |
| 12 | Experimento | 1:15 | Três cenários. Ciclo de cada rodada: restaurar, aquecer, carga, drenar, contar no banco. 20 VUs moderado / 600 estresse, timeout 30 s, 3–4 repetições. |
| 13 | Simulação | 0:45 | Ilustração, **não medição**. Intuição: síncrono acumula espera; fila acumula trabalho para depois. |
| 14 | Resultado: busca de perfil | 0:45 | Único caso em que síncrono vence com folga (56,2 × 36,5 req/s). Leitura simples, sem ganho com fila. |
| 15 | Resultado: orgânica | 0:45 | Ambos saudáveis. Síncrono mais rápido; fila acumula ~300 msgs, drena em ~43 s. |
| 16 | Resultado: pico | 1:15 | Síncrono colapsa: 5,2 req/s, p95 ≈ 30 s, 6,84% falhas, toda ação de celebridade estoura timeout. Com fila: 21,4 req/s, 0% falhas, drena em ~386 s. |
| 17 | Síntese | 1:00 | Inversão de posições conforme a topologia. 8–9× mais entradas de feed gravadas no pico. Falhas medidas de forma diferente nas duas. |
| 18 | Conclusão | 0:45 | Não há arquitetura universalmente melhor; depende do grau de quem inicia a publicação. |
| 19 | Limitações e futuros | 0:45 | Uma máquina, rodadas curtas, "pronto" com significados diferentes. Feed híbrido, autoescala de workers, nuvem. |
| 20 | Encerramento | — | Perguntas. |

Total: ~17 min.
