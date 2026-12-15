## Fontes consultadas e citadas

### Hyperf — Async Queue

- **Título:** *Async Queue*, documentação da branch 3.2.
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI/identificador:** branch 3.2 do repositório oficial; DOI não identificado.
- **URL:** https://github.com/hyperf/hyperf/blob/3.2/docs/en/async-queue.md .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** abstração de jobs com `handle()`, `DriverFactory` e `DriverInterface`; a documentação informa suporte apenas ao driver Redis e distingue esse componente das integrações com brokers como RabbitMQ.
- **Status:** consultada para esclarecimento técnico; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Karabey Aksakalli et al. (2021)

- **Título:** *Deployment and Communication Patterns in Microservice Architectures: A Systematic Literature Review*.
- **Autores:** Işıl Karabey Aksakalli; Turgay Çelik; Ahmet Burak Can; Bedir Tekinerdoğan.
- **Ano e publicação:** 2021; artigo científico em *Journal of Systems and Software*, v. 180, art. 111014.
- **DOI:** [10.1016/j.jss.2021.111014](https://doi.org/10.1016/j.jss.2021.111014).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** distinção entre padrões síncronos e assíncronos de comunicação e dependência da escolha em relação ao contexto arquitetural.
- **Status:** citada no artigo.

### PHP-FPM (2026)

- **Título:** *FastCGI Process Manager (FPM)*.
- **Autor institucional:** PHP Documentation Group.
- **Ano e tipo:** 2026; documentação oficial.
- **URL:** [php.net/manual/en/install.fpm.php](https://www.php.net/manual/en/install.fpm.php).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** gerenciamento de processos FastCGI, grupos de workers, modos de criação de processos e informações de estado.
- **Status:** citada no artigo.

### Swoole (2026)

- **Título:** *Swoole Documentation*.
- **Autor institucional:** Swoole.
- **Ano e tipo:** 2026; documentação oficial.
- **URL:** [wiki.swoole.com/en](https://wiki.swoole.com/en/).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** mecanismo de rede para PHP baseado em eventos assíncronos e corrotinas.
- **Status:** citada no artigo.

### RabbitMQ (2026)

- **Título:** *Consumer Acknowledgements and Publisher Confirms*.
- **Autor institucional:** RabbitMQ.
- **Ano e tipo:** 2026; documentação oficial.
- **URL:** [rabbitmq.com/docs/confirms](https://www.rabbitmq.com/docs/confirms).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** distinção entre confirmações de entrega pelo consumidor e confirmações ao publicador. Reconsultada em 8 nov. 2026 para implementar mensagens persistentes, filas duráveis, publisher confirms e ACK após commit no backend assíncrono.
- **Status:** citada no artigo.

### Neo4j (2026)

- **Título:** *Graph database concepts*.
- **Autor institucional:** Neo4j.
- **Ano e tipo:** 2026; documentação oficial (Neo4j Getting Started).
- **URL:** [neo4j.com/docs/getting-started/appendix/graphdb-concepts](https://neo4j.com/docs/getting-started/appendix/graphdb-concepts/).
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta:** modelo de grafo de propriedades do Neo4j, em que entidades são nós e as conexões são relacionamentos dirigidos e tipados (seções 2.5 e 4.3 do artigo).
- **Status:** citada no artigo (chave `neo4j2026`).

### Neo4j — Database Transactions

- **Título:** *Database Transactions*.
- **Autor institucional:** Neo4j.
- **Ano e tipo:** 2026; documentação oficial (Operations Manual).
- **URL:** [neo4j.com/docs/operations-manual/current/database-internals/transaction-management](https://neo4j.com/docs/operations-manual/current/database-internals/transaction-management/).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** fronteiras transacionais das operações no grafo e divisão de atualizações muito grandes.
- **Status:** consultada; deixou de ser citada em 14 dez. 2026, pois a chave `neo4j2026` passou a apontar para *Graph database concepts*, que fundamenta a afirmação feita no texto.

### MySQL (2026)

- **Título:** *MySQL 8.4 Reference Manual: START TRANSACTION, COMMIT, and ROLLBACK Statements*.
- **Autor institucional:** Oracle.
- **Ano e tipo:** 2026; documentação oficial.
- **URL:** [dev.mysql.com/doc/refman/8.4/en/commit.html](https://dev.mysql.com/doc/refman/8.4/en/commit.html).
- **Data de acesso:** 21 set. 2026.
- **Fundamenta:** início, confirmação e reversão de transações no MySQL.
- **Status:** citada no artigo.

### Piva, Ribeiro e Mata (2021)

- **Título:** *Networks with Growth and Preferential Attachment: Modelling and Applications*.
- **Autores:** Gabriel G. Piva; Fabiano L. Ribeiro; Angélica S. Mata.
- **Ano e publicação:** 2021; *Journal of Complex Networks*, v. 9, n. 1, art. cnab008.
- **DOI:** [10.1093/comnet/cnab008](https://doi.org/10.1093/comnet/cnab008).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** crescimento, conexão preferencial e distribuição desigual de conectividade.
- **Status:** citada no artigo.

### Liang (2021)

- **Título:** *Decreasing Social Contagion Effects in Diffusion Cascades: Modeling Message Spreading on Social Media*.
- **Autor:** Hai Liang.
- **Ano e publicação:** 2021; *Telematics and Informatics*, v. 62, art. 101623.
- **DOI:** [10.1016/j.tele.2021.101623](https://doi.org/10.1016/j.tele.2021.101623).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** variação dos efeitos de contágio e da homofilia conforme a profundidade das cascatas.
- **Status:** citada no artigo.

### Sepehr e Beigy (2022)

- **Título:** *Structural Virality Estimation and Maximization in Diffusion Networks*.
- **Autores:** Arman Sepehr; Hamid Beigy.
- **Ano e publicação:** 2022; *Expert Systems with Applications*, v. 206, art. 117657.
- **DOI:** [10.1016/j.eswa.2022.117657](https://doi.org/10.1016/j.eswa.2022.117657).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** virulência estrutural e distinção entre transmissão ampla e múltiplas gerações.
- **Status:** citada no artigo.

### Abella, San Miguel e Ramasco (2023)

- **Título:** *Aging in Binary-State Models: The Threshold Model for Complex Contagion*.
- **Autores:** David Abella; Maxi San Miguel; José J. Ramasco.
- **Ano e publicação:** 2023; *Physical Review E*, v. 107, n. 2, art. 024101.
- **DOI:** [10.1103/PhysRevE.107.024101](https://doi.org/10.1103/PhysRevE.107.024101).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** relação entre topologia, condições de cascata e dinâmica temporal em modelos de limiar.
- **Status:** citada no artigo.

### Zareie e Sakellariou (2023)

- **Título:** *Influence Maximization in Social Networks: A Survey of Behaviour-Aware Methods*.
- **Autores:** Ahmad Zareie; Rizos Sakellariou.
- **Ano e publicação:** 2023; *Social Network Analysis and Mining*, v. 13, n. 1, art. 78.
- **DOI:** [10.1007/s13278-023-01078-9](https://doi.org/10.1007/s13278-023-01078-9).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** seleção de sementes, medidas de centralidade e métodos de maximização de influência atentos ao comportamento.
- **Status:** citada no artigo.

### Camilli, Janes e Russo (2022)

- **Título:** *Automated Test-Based Learning and Verification of Performance Models for Microservices Systems*.
- **Autores:** Matteo Camilli; Andrea Janes; Barbara Russo.
- **Ano e publicação:** 2022; *Journal of Systems and Software*, v. 187, art. 111225.
- **DOI:** [10.1016/j.jss.2022.111225](https://doi.org/10.1016/j.jss.2022.111225).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** testes com cargas realistas e comparação controlada de configurações para análise de desempenho e escalabilidade.
- **Status:** consultada; não citada na versão atual do artigo.

### Cabane e Farias (2024)

- **Título:** *On the Impact of Event-Driven Architecture on Performance: An Exploratory Study*.
- **Autores:** Hebert Cabane; Kleinner Farias.
- **Ano e publicação:** 2024; *Future Generation Computer Systems*, v. 153, p. 52–69.
- **DOI:** [10.1016/j.future.2023.10.021](https://doi.org/10.1016/j.future.2023.10.021).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** avaliação empírica de arquitetura orientada a eventos com métricas de recursos, tempo de resposta, throughput e tráfego de rede.
- **Status:** citada no artigo.

### Kotiranta, Junkkari e Nummenmaa (2022)

- **Título:** *Performance of Graph and Relational Databases in Complex Queries*.
- **Autores:** Petri Kotiranta; Marko Junkkari; Jyrki Nummenmaa.
- **Ano e publicação:** 2022; *Applied Sciences*, v. 12, n. 13, art. 6490.
- **DOI:** [10.3390/app12136490](https://doi.org/10.3390/app12136490).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** comparação de desempenho entre Neo4j, MySQL e MariaDB e influência do tipo de consulta, de índices e de otimizações.
- **Status:** citada no artigo.

### Juul e Ugander (2021)

- **Título:** *Comparing Information Diffusion Mechanisms by Matching on Cascade Size*.
- **Autores:** Jonas L. Juul; Johan Ugander.
- **Ano e publicação:** 2021; *Proceedings of the National Academy of Sciences*, v. 118, n. 46.
- **DOI:** [10.1073/pnas.2100786118](https://doi.org/10.1073/pnas.2100786118).
- **Fundamenta:** controle do tamanho das cascatas na comparação de mecanismos de difusão.
- **Status:** citada no artigo.

### OpenTelemetry (2026)

- **Título:** *What is OpenTelemetry?*.
- **Autor institucional:** OpenTelemetry.
- **Ano e tipo:** 2026; documentação oficial do projeto OpenTelemetry.
- **URL:** [opentelemetry.io/docs/what-is-opentelemetry](https://opentelemetry.io/docs/what-is-opentelemetry/).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** definição do OpenTelemetry como framework independente de fornecedor para sinais de observabilidade.
- **Status:** consultada; removida do artigo em 15 dez. 2026 (a instrumentação ficou desligada nas medições e não contribuiu para os resultados).

### Tzanettis et al. (2022)

- **Título:** *Data Fusion of Observability Signals for Assisting Orchestration of Distributed Applications*.
- **Autores:** Ioannis Tzanettis; Christina-Maria Androna; Anastasios Zafeiropoulos; Eleni Fotopoulou; Symeon Papavassiliou.
- **Ano e publicação:** 2022; artigo científico em *Sensors*, v. 22, n. 5, art. 2061.
- **DOI:** [10.3390/s22052061](https://doi.org/10.3390/s22052061).
- **URL:** [pmc.ncbi.nlm.nih.gov/articles/PMC8915136](https://pmc.ncbi.nlm.nih.gov/articles/PMC8915136/).
- **Data de acesso:** 30 ago. 2026.
- **Fundamenta:** definição de observabilidade em sistemas distribuídos, distinção em relação ao monitoramento, complementaridade e correlação entre métricas, logs e rastros e associação desses sinais a latência, erros e utilização de recursos.
- **Status:** citada no artigo.

### Gil (2022)

- **Título:** *Como elaborar projetos de pesquisa*.
- **Autor:** Antônio Carlos Gil.
- **Ano e publicação:** 2022; livro acadêmico, 7. ed., Barueri: Atlas.
- **Fundamenta:** classificação das pesquisas científicas apresentada na seção de metodologia.
- **Status:** citada no artigo.

### Wazlawick (2021)

- **Título:** *Metodologia de pesquisa para ciência da computação*.
- **Autor:** Raul Sidnei Wazlawick.
- **Ano e publicação:** 2021; livro acadêmico, 3. ed., Rio de Janeiro: LTC.
- **Fundamenta:** classificação e planejamento metodológico de pesquisas em ciência da computação.
- **Status:** citada no artigo.

### Rinha de Backend (2023 Q3)

- **Título:** *Rinha de Backend - Edição 2023 Q3*.
- **Autores:** Zan Franceschi (perfil `zanfranceschi`) e colaboradores do repositório.
- **Ano e tipo:** 2023; repositório oficial, regulamento e código-fonte do teste de estresse, publicados no GitHub.
- **DOI:** não identificado; identificador do repositório: `zanfranceschi/rinha-de-backend-2023-q3`.
- **URL:** [repositório original](https://github.com/zanfranceschi/rinha-de-backend-2023-q3).
- **Arquivos consultados:** `README.md`, `INSTRUCOES.md`, `rinha-primeira-fase.sh`, `rinha-final-live.sh`, `stress-test/README.md`, `stress-test/geracao_recursos.py`, `stress-test/run-test-aws.sh`, `stress-test/user-files/simulations/rinhabackend/RinhaBackendSimulation.scala` e `teste/gatling/user-files/simulations/rinhabackend/RinhaBackendSimulation.scala`.
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** uso de Gatling, cenários simultâneos de criação/consulta e buscas, fase inicial de 25 segundos, rampas de chegada de três minutos, limites globais de 1,5 CPU e 3 GB de memória, execução com duas instâncias atrás de Nginx e classificação por quantidade persistida. Os scripts do torneio usam `stress-test/`, cuja simulação tem taxas finais de 600, 100 e 40 usuários por segundo; a cópia em `teste/gatling/` tem taxas finais de 300, 50 e 20. O gerador solicita 100.000 payloads e 5.000 termos de busca, consumidos circularmente pela simulação, sem definir população social inicial. Inserts são registros de pessoas persistidos, auditados por `/contagem-pessoas`, e não comandos de escrita ou respostas HTTP. A simulação não tem grafo social nem patamar de pico; o script da primeira fase solicita contagem após encerrar o gerador, sem espera adicional explícita para recuperação.
- **Status:** consultada para esclarecimento técnico; não citada no artigo.

### Fielding, Nottingham e Reschke (2022)

- **Título:** *HTTP Semantics* (RFC 9110).
- **Autores:** Roy T. Fielding; Mark Nottingham; Julian Reschke (editores).
- **Ano e tipo:** 2022; padrão técnico oficial IETF, publicado pelo RFC Editor, STD 97.
- **DOI:** [10.17487/RFC9110](https://doi.org/10.17487/RFC9110).
- **URL:** [rfc-editor.org/rfc/rfc9110.html](https://www.rfc-editor.org/rfc/rfc9110.html).
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** distinção entre 201 (recurso criado) e 202 (processamento aceito e ainda não concluído) na discussão do contrato da API.
- **Status:** consultada e referenciada na documentação técnica; não citada no artigo.

### Docker — Compose Deploy Specification

- **Título:** *Compose Deploy Specification*.
- **Autor institucional:** Docker.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI:** não identificado.
- **URL:** [docs.docker.com/reference/compose-file/deploy](https://docs.docker.com/reference/compose-file/deploy/).
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** configuração de recursos e caráter opcional da especificação de deploy; necessidade de verificar os limites efetivos no ambiente experimental.
- **Status:** consultada e referenciada na documentação técnica; não citada no artigo. Ano não verificado; avaliar o critério temporal antes de uso acadêmico.

### Grafana Labs — Open and closed models

- **Título:** *Open and closed models*.
- **Autor institucional:** Grafana Labs.
- **Ano e tipo:** documentação oficial contínua do k6; ano de publicação não identificado.
- **DOI:** não identificado.
- **URL:** [grafana.com/docs/k6/latest/using-k6/scenarios/concepts/open-vs-closed](https://grafana.com/docs/k6/latest/using-k6/scenarios/concepts/open-vs-closed/).
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** distinção entre modelos aberto e fechado de geração de carga e dependência entre duração das iterações e taxa de chegada no modelo fechado.
- **Status:** consultada e referenciada na documentação técnica; não citada no artigo. Ano não verificado; avaliar o critério temporal antes de uso acadêmico.


### Grafana Labs — k6: executores e relatórios

- **Títulos:** *Ramping arrival rate*, *JSON* e *Custom summary*.
- **Autor institucional:** Grafana Labs e colaboradores do k6.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI:** não identificado; repositório oficial `grafana/k6-docs`.
- **URLs:** [executor](https://grafana.com/docs/k6/latest/using-k6/scenarios/executors/ramping-arrival-rate/), [JSON](https://grafana.com/docs/k6/latest/results-output/real-time/json/) e [resumo personalizado](https://grafana.com/docs/k6/latest/results-output/end-of-test/custom-summary/).
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** modelo de chegada com taxas variáveis e VUs limitados, exportação de pontos de métricas com timestamps em JSON por linha e resumo agregado por `handleSummary()`. Documentação consultada também via Context7, com exemplos da versão 2.3.x; execução local validada com k6 2.3.0.
- **Status:** consultada para implementar o gerador e o relatório técnico; não citada no artigo. Ano não verificado; avaliar o critério temporal antes de uso acadêmico.

### OpenAPI Initiative — OpenAPI Specification 3.1.1

- **Título:** *OpenAPI Specification v3.1.1*.
- **Autores:** OpenAPI Initiative; editores Darrel Miller, Henry Andrews, Jeremy Whitlock, Lorna Mitchell, Marsh Gardiner, Miguel Quintero, Mike Kistler, Ron Ratovsky e Tony Tam.
- **Ano e tipo:** 2024, publicada em 24 de outubro; especificação técnica oficial, Linux Foundation.
- **DOI:** não identificado; identificador persistente de versão: OpenAPI 3.1.1.
- **URL:** [spec.openapis.org/oas/v3.1.1.html](https://spec.openapis.org/oas/v3.1.1.html).
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** estrutura da descrição OpenAPI em YAML, operações HTTP, parâmetros, schemas, respostas e componentes reutilizáveis de `code/docs/openapi.yaml`.
- **Status:** consultada para documentação técnica; não citada no artigo.

### Hyperf — inicialização e servidor HTTP

- **Título:** *Hyperf documentation* e *hyperf-skeleton*, branch 3.1 (convenções de bootstrap); *Dependency Injection*, branch 3.2, e skeleton oficial em `master` (organização e injeção de dependências).
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação e código oficiais contínuos; ano de publicação não identificado.
- **DOI/identificador:** não identificado; repositórios oficiais Hyperf.
- **URLs:** https://github.com/hyperf/hyperf e https://github.com/hyperf/hyperf-skeleton/tree/3.1 ; https://github.com/hyperf/hyperf-skeleton ; https://github.com/hyperf/hyperf/blob/3.2/docs/en/di.md .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** inicialização do contêiner, registro de rotas, callbacks e configuração do servidor HTTP; a implementação usa dependências 3.2 travadas no Composer por compatibilidade com PHP 8.4. Reconsultada em 8 nov. 2026 para planejar a refatoração: organização do skeleton, controllers criados pelo contêiner, injeção por construtor, bindings e cuidados com objetos de longa duração e estado por corrotina. A separação proposta entre serviços, repositórios e worker é uma decisão local, não uma estrutura obrigatória do framework.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Docker — Services

- **Título:** *Services* (Compose file reference).
- **Autor institucional:** Docker.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI:** não identificado.
- **URL:** https://docs.docker.com/reference/compose-file/services/ .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** limites `cpus`, `mem_limit`, `memswap_limit`, healthchecks e condições de inicialização do Compose. Limites efetivos verificados com Docker, sem presumir aplicação apenas pelo YAML.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Neo4j — HTTP API: Transactions

- **Título:** *Transactions* (HTTP API).
- **Autor institucional:** Neo4j.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI:** não identificado.
- **URL:** https://neo4j.com/docs/http-api/current/transactions/ .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** endpoint transacional HTTP, parâmetros, confirmação atômica e erros retornados no corpo; usado para persistência em lotes e outbox na mesma transação.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### RabbitMQ — identidade do nó e diretório persistente

- **Títulos:** *Clustering Guide*, *Configuration* e *File and Directory Locations*.
- **Autor institucional:** RabbitMQ.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI:** não identificado.
- **URLs:** https://www.rabbitmq.com/docs/clustering , https://www.rabbitmq.com/docs/configure e https://www.rabbitmq.com/docs/relocate .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** nome padrão do nó derivado do hostname e diretório de dados derivado desse nome; hostname fixo no Compose para preservar acesso às filas ao recriar o container.
- **Status:** consultada para recuperação operacional; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Hyperf — Validation

- **Título:** *Validation* e código do componente `hyperf/validation` v3.2.5.
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação e código oficiais contínuos; ano de publicação não identificado.
- **DOI/identificador:** versão v3.2.5 do componente; DOI não identificado.
- **URLs:** https://github.com/hyperf/hyperf/blob/master/docs/en/validation.md e https://github.com/hyperf/hyperf/tree/v3.2.5/src/validation .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** uso de `FormRequest`, `rules()`, `validated()`, `ValidationMiddleware` e tratamento de `ValidationException`. Documentação consultada via Context7 e comportamento conferido no código da dependência instalada. Componente oficial adotado para substituir regras comuns manuais de entrada, preservando o contrato estrito da API; sem alteração de arquitetura ou infraestrutura.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Hyperf — Helpers e Stringable

- **Título:** *3.1 Upgrade Guide — Utils package changes* e código de `Hyperf\Stringable\Str`.
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação e código oficiais contínuos; ano de publicação não identificado.
- **DOI:** não identificado.
- **URLs:** https://github.com/hyperf/hyperf/blob/master/docs/en/upgrade/3.1.md e https://github.com/hyperf/hyperf/blob/3.2/src/stringable/src/Str.php .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** existência de helpers oficiais, separação em componentes e métodos `Str::isUuid()` e `Str::uuid()`. Documentação consultada via Context7 e métodos conferidos na dependência instalada; geração de UUID exige `ramsey/uuid`, ausente no lock atual.
- **Verificação na implementação em 8 nov. 2026:** instalado `hyperf/amqp` v3.2.5 pelo Composer e consultados os fontes distribuídos de `ConnectionFactory`, `AMQPConnection`, `Params`, `ConfigProvider`, `IO/IOFactory`, `IO/SwooleIO`, `Listener/MainWorkerStartListener` e a configuração publicada. A integração usa a fábrica oficial com canais exclusivos; o adaptador local preserva publicação obrigatória e confirmações.
- **Status:** consultada para revisão técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Hyperf — Request e parsing JSON

- **Título:** *Request* e implementação de `JsonParser`.
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação e código oficiais contínuos; ano de publicação não identificado.
- **DOI:** não identificado.
- **URLs:** https://github.com/hyperf/hyperf/blob/master/docs/en/request.md e https://github.com/hyperf/hyperf/blob/3.2/src/http-message/src/Server/Request/JsonParser.php .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** leitura nativa de dados JSON; na dependência instalada, `JsonParser` lança `BadRequestHttpException` para JSON malformado por padrão. Conferência da duplicação de parsing em `Input::body`, removida em favor de `getParsedBody()`; preservadas as exigências de mídia JSON e corpo como objeto na aplicação.
- **Verificação na implementação em 8 nov. 2026:** instalado `hyperf/amqp` v3.2.5 pelo Composer e consultados os fontes distribuídos de `ConnectionFactory`, `AMQPConnection`, `Params`, `ConfigProvider`, `IO/IOFactory`, `IO/SwooleIO`, `Listener/MainWorkerStartListener` e a configuração publicada. A integração usa a fábrica oficial com canais exclusivos; o adaptador local preserva publicação obrigatória e confirmações.
- **Status:** consultada para revisão técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Hyperf — AMQP

- **Título:** *AMQP*, documentação da branch 3.2.
- **Código oficial complementar consultado:** `src/amqp/src/{Producer,Consumer,ConnectionFactory,AMQPConnection,Builder,ConfigProvider}.php`, `src/amqp/src/Message/ConsumerMessage.php`, `src/amqp/src/Listener/BeforeMainServerStartListener.php`, `src/amqp/publish/amqp.php`, `src/amqp/composer.json` e `src/process/src/AbstractProcess.php`, na branch 3.2 de https://github.com/hyperf/hyperf .
- **Autores institucionais:** Hyperf e seus colaboradores.
- **Ano e tipo:** documentação oficial contínua; ano de publicação não identificado.
- **DOI/identificador:** branch 3.2 do repositório oficial; DOI não identificado.
- **URL:** https://github.com/hyperf/hyperf/blob/3.2/docs/en/amqp.md .
- **Data de acesso:** 8 nov. 2026.
- **Fundamenta:** componente oficial com produtores, consumidores, pool de conexões, QoS, resultados de confirmação e criação e recuperação de processos consumidores. Consultado para avaliar sobreposição com o transporte RabbitMQ e o ciclo do worker locais; a documentação não estabelece substituição direta da coleta em lotes nem da outbox do projeto.
- **Reconsulta em 8 nov. 2026:** análise para planejar a refatoração, sem implementação. O produtor aceita confirmação, mas chama `basic_publish` sem `mandatory`; o consumidor processa uma mensagem por callback e converte exceções não tratadas em `Result::DROP`. A fábrica gerencia conexões e canais com suporte a corrotinas. Esses comportamentos exigem preservar explicitamente detecção de publicação sem rota, ACK após transação em lote, recuperação de falhas e inicialização das filas antes de aceitar posts com o worker parado. O componente continua dependendo de `php-amqplib/php-amqplib`. Código da branch consultado, sem resolução ou execução de uma versão instalada de `hyperf/amqp`.
- **Verificação na implementação em 8 nov. 2026:** instalado `hyperf/amqp` v3.2.5 pelo Composer e consultados os fontes distribuídos de `ConnectionFactory`, `AMQPConnection`, `Params`, `ConfigProvider`, `IO/IOFactory`, `IO/SwooleIO`, `Listener/MainWorkerStartListener` e a configuração publicada. A integração usa a fábrica oficial com canais exclusivos; o adaptador local preserva publicação obrigatória e confirmações.
- **Status:** consultada para revisão técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### Neo4j — Cypher Manual e Cypher Cheat Sheet: constraints, índices e planos

- **Títulos:** *Constraints*, *Search-performance indexes*, *Planning and tuning* (Cypher Manual) e *Cypher Cheat Sheet*.
- **Autor institucional:** Neo4j.
- **Ano e tipo:** documentação oficial contínua (versão `current`); ano de publicação não identificado.
- **DOI:** não identificado.
- **URLs:** https://neo4j.com/docs/cypher-manual/current/constraints/ , https://neo4j.com/docs/cypher-manual/current/indexes/search-performance-indexes/overview/ , https://neo4j.com/docs/cypher-manual/current/planning-and-tuning/ e https://neo4j.com/docs/cypher-cheat-sheet/current/ .
- **Data de acesso:** 11 nov. 2026.
- **Fundamenta:** constraints compostas e de chave em relações indisponíveis na Community Edition (cheat sheet); uso de índices de relação, constraints de unicidade e leitura de planos `PROFILE` na remodelagem do backend Hyperf. A disponibilidade de constraint de unicidade em relação com propriedade única foi verificada empiricamente no Neo4j 5.26.32 Community.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar critério temporal antes de uso acadêmico.

### OpenTelemetry PHP — SDK e exportador OTLP

- **Títulos:** *PHP* (introdução), *Exporters* e pacotes `open-telemetry/sdk` e `open-telemetry/exporter-otlp`.
- **Autores institucionais:** OpenTelemetry e seus colaboradores.
- **Ano e tipo:** documentação e código oficiais contínuos; ano de publicação não identificado.
- **DOI/identificador:** não identificado; repositórios oficiais `opentelemetry-php/sdk` e `opentelemetry-php/exporter-otlp`.
- **URLs:** https://opentelemetry.io/docs/languages/php/ , https://opentelemetry.io/docs/languages/php/exporters/ e https://github.com/opentelemetry-php/exporter-otlp .
- **Data de acesso:** 15 nov. 2026.
- **Fundamenta:** instrumentação de rastreamento via SDK PHP sem a extensão C, montagem de `TracerProvider`, amostragem por proporção de trace (`TraceIdRatioBasedSampler`) e exportação por OTLP/HTTP para um backend compatível. Usados para instrumentar os spans de compartilhamento nas duas composições e exportar os traces ao Jaeger.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano não verificado; avaliar o critério temporal antes de uso acadêmico.

### W3C — Trace Context

- **Título:** *Trace Context* (W3C Recommendation), com o formato do cabeçalho `traceparent`.
- **Autores institucionais:** World Wide Web Consortium (W3C); editores da especificação Trace Context.
- **Ano e tipo:** 2021; recomendação técnica oficial do W3C (Level 1).
- **DOI/identificador:** não identificado; identificador de versão: W3C Recommendation de 23 nov. 2021.
- **URL:** https://www.w3.org/TR/2021/REC-trace-context-1-20211123/ .
- **Data de acesso:** 15 nov. 2026.
- **Fundamenta:** formato `version-trace_id-parent_id-trace_flags` do cabeçalho `traceparent` e a propagação de contexto entre serviços; base para a injeção manual do `traceparent` nos cabeçalhos AMQP e a reconstrução do contexto no worker da composição assíncrona.
- **Status:** consultada para implementação técnica; não citada no artigo.

### Jaeger — backend de rastreamento e ingestão OTLP

- **Títulos:** *Getting Started* (imagem `all-in-one`, variável `COLLECTOR_OTLP_ENABLED`, portas OTLP 4317/4318 e UI 16686) e *Introducing native support for OpenTelemetry in Jaeger*.
- **Autores institucionais:** The Jaeger Authors (CNCF) e colaboradores.
- **Ano e tipo:** documentação oficial contínua e artigo técnico do projeto; ano de publicação da documentação não identificado.
- **DOI/identificador:** não identificado; repositório oficial `jaegertracing/jaeger`, imagem `jaegertracing/all-in-one`.
- **URLs:** https://www.jaegertracing.io/docs/latest/getting-started/ e https://medium.com/jaegertracing/introducing-native-support-for-opentelemetry-in-jaeger-eb661be8183c .
- **Data de acesso:** 15 nov. 2026.
- **Fundamenta:** ingestão nativa de OTLP (gRPC 4317 e HTTP 4318) habilitada por `COLLECTOR_OTLP_ENABLED=true` e visualização dos traces na UI (16686); adotado como backend de rastreamento fora do orçamento de recursos das arquiteturas.
- **Status:** consultada para implementação técnica; não citada no artigo. Ano da documentação não verificado; avaliar o critério temporal antes de uso acadêmico.

### Diestel (2024)

- **Título:** *Graph Theory*, 6. ed.
- **Autor:** Reinhard Diestel.
- **Ano e publicação:** 2024; livro acadêmico, Springer (Berlin), série Graduate Texts in Mathematics, v. 173.
- **DOI:** [10.1007/978-3-662-70107-2](https://doi.org/10.1007/978-3-662-70107-2).
- **Data de acesso:** 11 dez. 2026 (metadados conferidos na página da Springer).
- **Fundamenta:** definição formal de grafo como par de conjuntos de vértices e arestas (Seção 2.1).
- **Status:** citada no artigo.

### Cormen et al. (2022)

- **Título:** *Introduction to Algorithms*, 4. ed.
- **Autores:** Thomas H. Cormen; Charles E. Leiserson; Ronald L. Rivest; Clifford Stein.
- **Ano e publicação:** 2022; livro acadêmico, The MIT Press (Cambridge, MA). ISBN 978-0-262-04630-5.
- **Data de acesso:** 11 dez. 2026 (metadados conferidos no WorldCat).
- **Fundamenta:** grafos dirigidos como pares ordenados e definição de grau de saída (Seção 2.1).
- **Status:** citada no artigo.

### Van Steen e Tanenbaum (2023)

- **Título:** *Distributed Systems*, 4. ed.
- **Autores:** Maarten van Steen; Andrew S. Tanenbaum.
- **Ano e publicação:** 2023; livro acadêmico publicado pelos autores (distributed-systems.net). ISBN 978-90-815406-3-6.
- **URL:** https://www.distributed-systems.net/ .
- **Data de acesso:** 11 dez. 2026.
- **Fundamenta:** definição de sistema distribuído, falhas independentes e ausência de relógio global, comunicação síncrona e assíncrona orientada a mensagens, consistência eventual (Seção 2.3).
- **Status:** citada no artigo.

### Hyperf (2026)

- **Título:** *Hyperf: a coroutine framework that focuses on hyperspeed and flexibility* (README oficial).
- **Autor institucional:** Hyperf.
- **Ano e tipo:** 2026; documentação oficial no repositório do projeto.
- **URL:** https://github.com/hyperf/hyperf .
- **Data de acesso:** 11 dez. 2026.
- **Fundamenta:** Hyperf como framework PHP de alto desempenho baseado em corrotinas (Swoole/Swow), com clientes compatíveis para AMQP (Seção 4.3).
- **Status:** citada no artigo.

### Atualizações de uso (11 dez. 2026)

- **Abella, San Miguel e Ramasco (2023):** resultado acrescentado na Seção 3 (envelhecimento não altera a condição de cascata, mas desacelera a propagação), conferido no resumo em arXiv 2209.05990.
- **Cabane e Farias (2024):** resultado acrescentado nas Seções 3 e 6.4 (versão monolítica com menor consumo de recursos e menor tempo de resposta), conferido no resumo na página do autor (kleinnerfarias.github.io).
- **Kotiranta, Junkkari e Nummenmaa (2022):** resultado acrescentado nas Seções 3 e 6.4 (Neo4j melhor em consultas simples; MariaDB melhor com o aumento da complexidade), conferido no resumo no DOAJ.
- **Oracle, MySQL (2026):** referência trocada do manual 8.4 para o *MySQL 8.0 Reference Manual: START TRANSACTION, COMMIT, and ROLLBACK Statements* (https://dev.mysql.com/doc/refman/8.0/en/commit.html, acesso em 11 dez. 2026), versão usada no experimento.
- **Van Steen e Tanenbaum (2023):** passa a fundamentar também as técnicas de escalabilidade (ocultar latência de comunicação, replicação e seu custo de atualização) na Seção 2.3.

### Kemp (2025)

- **Título:** *Digital 2026: Global Overview Report*.
- **Autor:** Simon Kemp (DataReportal, em parceria com Kepios, We Are Social e Meltwater).
- **Ano e tipo:** 2025 (publicado em out. 2025); relatório de mercado.
- **URL:** https://datareportal.com/reports/digital-2026-global-overview-report .
- **Data de acesso:** 11 dez. 2026.
- **Fundamenta:** 5,66 bilhões de identidades de usuários de redes sociais, 68,7% da população mundial, no início de outubro de 2025 (Introdução, relevância do tema).
- **Status:** citada no artigo.

### Maharjan et al. (2023)

- **Título:** *Benchmarking Message Queues*.
- **Autores:** Rokin Maharjan; Md Showkat Hossain Chy; Muhammad Ashfakur Arju; Tomas Cerny.
- **Ano e publicação:** 2023; artigo científico em *Telecom*, v. 4, n. 2, p. 298-312.
- **DOI:** [10.3390/telecom4020018](https://doi.org/10.3390/telecom4020018).
- **Data de acesso:** 11 dez. 2026.
- **Fundamenta:** comparação entre RabbitMQ, Kafka, Redis e ActiveMQ Artemis; Kafka com maior vazão, RabbitMQ em segundo, Redis com menor latência (Seção 3).
- **Status:** consultada; removida do artigo em 14 dez. 2026.

### Monteiro, Sá e Bernardino (2023)

- **Título:** *Experimental Evaluation of Graph Databases: JanusGraph, Nebula Graph, Neo4j, and TigerGraph*.
- **Autores:** Jéssica Monteiro; Filipe Sá; Jorge Bernardino.
- **Ano e publicação:** 2023; artigo científico em *Applied Sciences*, v. 13, n. 9, art. 5770.
- **DOI:** [10.3390/app13095770](https://doi.org/10.3390/app13095770).
- **Data de acesso:** 11 dez. 2026.
- **Fundamenta:** Neo4j com menor tempo de carga e de consulta e menor uso de CPU e memória entre os quatro bancos avaliados (Seções 3 e 6.4).
- **Status:** consultada; removida do artigo em 14 dez. 2026.

### Pröllochs e Feuerriegel (2023)

- **Título:** *Mechanisms of True and False Rumor Sharing in Social Media: Collective Intelligence or Herd Behavior?*.
- **Autores:** Nicolas Pröllochs; Stefan Feuerriegel.
- **Ano e publicação:** 2023; artigo científico em *Proceedings of the ACM on Human-Computer Interaction*, v. 7, p. 1-38.
- **DOI:** [10.1145/3610078](https://doi.org/10.1145/3610078). Metadados conferidos no Crossref; 30 citações registradas no Crossref.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** efeito manada em cascatas reais; análise de 126.301 cascatas do Twitter, com espalhamento de rumores falsos associado a comportamento de manada em maior profundidade de cascata (Seção 2.2).
- **Status:** consultada (resumo e metadados); sugerida para a Seção 2.2, ainda não citada.

### Zhou et al. (2021)

- **Título:** *A Survey of Information Cascade Analysis: Models, Predictions, and Recent Advances*.
- **Autores:** Fan Zhou; Xovee Xu; Goce Trajcevski; Kunpeng Zhang.
- **Ano e publicação:** 2021; artigo de revisão em *ACM Computing Surveys*, v. 54, p. 1-36.
- **DOI:** [10.1145/3433000](https://doi.org/10.1145/3433000). Metadados conferidos no Crossref; 231 citações registradas no Crossref.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** modelos e predição de popularidade de cascatas de informação, base para o conceito de viralização (Seção 2.2).
- **Status:** consultada (metadados e título); sugerida para a Seção 2.2, ainda não citada. Conteúdo além do resumo não verificado.

### Kleppmann e Riccomini (2026)

- **Título:** *Designing Data-Intensive Applications*. 2. ed.
- **Autores:** Martin Kleppmann; Chris Riccomini.
- **Ano e publicação:** 2026; livro, O'Reilly Media (fev. 2026), 672 p.
- **ISBN:** 9781098119065 (impresso); 9781098119027 (digital).
- **URL:** <https://www.oreilly.com/library/view/designing-data-intensive-applications/9781098119058/>.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** replicação, consistência, filas e processamento assíncrono em sistemas distribuídos (Seção 2.3).
- **Status:** consultada (página do editor e sumário); sugerida para a Seção 2.3, ainda não citada. Capítulos e páginas a conferir antes de citar.

### Bação e Guerreiro (2026)

- **Título:** *Consistency challenges in event-driven microservices: a literature review on data, process, and system evolution*.
- **Autores:** Joaquim Luz Bação; Sérgio Guerreiro.
- **Ano e publicação:** 2026; artigo científico (revisão de literatura) em *Computing* (Springer), v. 108, art. 110.
- **DOI:** [10.1007/s00607-026-01701-5](https://doi.org/10.1007/s00607-026-01701-5). Acesso aberto.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** arquiteturas orientadas a eventos dependem de propagação confiável de eventos e convergência eventual em vez de garantias ACID estritas; consistência como desafio central (Seção 2.3).
- **Status:** consultada (texto integral); sugerida para a Seção 2.3, ainda não citada.

### Usman et al. (2022)

- **Título:** *A Survey on Observability of Distributed Edge & Container-Based Microservices*.
- **Autores:** Muhammad Usman; Simone Ferlin; Anna Brunstrom; Javid Taheri.
- **Ano e publicação:** 2022; artigo de revisão em *IEEE Access*, v. 10, p. 86904-86919.
- **DOI:** [10.1109/ACCESS.2022.3193102](https://doi.org/10.1109/ACCESS.2022.3193102). Metadados conferidos no Crossref; 139 citações registradas no Crossref.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** observabilidade de microsserviços em contêineres por métricas, logs e rastreamento de desempenho de ponta a ponta (Seção 2.6).
- **Status:** consultada (resumo e metadados); sugerida para a Seção 2.6, ainda não citada.

### Kosińska et al. (2023)

- **Título:** *Toward the Observability of Cloud-Native Applications: The Overview of the State-of-the-Art*.
- **Autores:** Joanna Kosińska; Bartosz Baliś; Marek Konieczny; Maciej Malawski; Sławomir Zieliński.
- **Ano e publicação:** 2023; mapeamento sistemático em *IEEE Access*, v. 11, p. 73036-73052.
- **DOI:** [10.1109/ACCESS.2023.3281860](https://doi.org/10.1109/ACCESS.2023.3281860). Metadados conferidos no Crossref; 72 citações registradas no Crossref.
- **Data de acesso:** 14 dez. 2026.
- **Fundamenta (proposta):** estado da arte da observabilidade em aplicações nativas de nuvem; 56 estudos de 2018 a 2022 (Seção 2.6).
- **Status:** consultada (resumo e metadados); sugerida para a Seção 2.6, ainda não citada.
