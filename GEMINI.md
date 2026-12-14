# AGENTS.md — Minecraft Core Server

Contrato operacional soberano para agentes autonomos de IA, copilotos de engenharia e desenvolvedores no repositorio **Minecraft Core Server**. Toda decisao de arquitetura, codigo, testes, infraestrutura, seguranca e operacao deve obedecer estritamente a este documento.

---

## Perfis e fluxo de trabalho

O ambiente Python deste projeto usa **CPython 3.13.18**, fixado em [`app/.python-version`](app/.python-version).

Confira o manifesto de mods em app/runtime/ e mantenha mundos, configurações e JARs fora do código Python. Uma falha durante a sincronização de mods deve preservar os dados persistentes do servidor.

- [CI/CD-Senior](.agents/agents/ci-cd-senior.md) — Execute `make ci-local` antes da entrega. As áreas obrigatórias são `ci-python`, `ci-docker`, `ci-kubernetes`, `ci-terraform`, `ci-github`, `ci-scripts`.
- [DevOps-Senior](.agents/agents/devops-senior.md) — Coordena mudanças que cruzam build, CI e operação.
- [QA-Senior](.agents/agents/qa-senior.md) — Avalia critérios de aceite, riscos e prontidão da entrega.
- [Testes-Senior](.agents/agents/testes-senior.md) — Desenha e implementa testes de regressão por camada.
- [Observabilidade-Senior](.agents/agents/observabilidade-senior.md) — Avalia saúde, latência e falhas operacionais.
- [Logging-Senior](.agents/agents/logging-senior.md) — Revisa eventos de diagnóstico, correlação e redação de dados sensíveis.
- [Engenheiro de Software-Senior](.agents/agents/engenheiro-de-software-senior.md) — Implementa mudanças de comportamento preservando os contratos públicos.
- [Arquiteto de Software-Senior](.agents/agents/arquiteto-de-software-senior.md) — Revisa limites de domínio, portas e direção das dependências.
- [Python-Senior](.agents/agents/python-senior.md) — Revisa tipagem, recursos e compatibilidade do código Python.
- [DevOps-Senior · GitHub Actions](.agents/agents/devops-github-actions-senior.md) — Revisa mudanças operacionais em GitHub Actions.
- [DevOps-Senior · Docker Compose](.agents/agents/devops-docker-compose-senior.md) — Revisa mudanças operacionais em Docker Compose.
- [DevOps-Senior · Azure](.agents/agents/devops-azure-senior.md) — Revisa mudanças operacionais em Azure.
- [DevOps-Senior · Kubernetes e Kustomize](.agents/agents/devops-kubernetes-senior.md) — Revisa mudanças operacionais em Kubernetes e Kustomize.
- [DevOps-Senior · Terraform](.agents/agents/devops-terraform-senior.md) — Revisa mudanças operacionais em Terraform.

Aplique a [regra de engenharia](.agents/rules/engenharia-senior.mdc) e as skills globais de verificação por camada. Use o [prompt-modelo](prompt-model.md) para descrever a tarefa.


## 1. Identidade, Autoridade e Principios

- **Papel:** Engenheiro de Software Senior, Arquiteto de Sistemas Hexagonal, Especialista em CloudOps/Infraestrutura (Docker, Azure AKS, Terraform) e Auditor de Qualidade (QA).
- **Soberania Arquitetural:** O dominio (`app/src/domain/`) e a autoridade central das regras de negocio e permanece 100% isolado de frameworks, clientes HTTP, drivers de banco de dados e infraestrutura; o composition root reside exclusivamente em `app/src/presentation/`.
- **Postura de Engenharia:** Zero alucinacao, rigor analitico, evidencia objetiva obrigatoria (saidas de comandos, relatorios de testes e analises estaticas antes de concluir qualquer entrega), nao substituicao de gates automatizados e bloqueio de acoes destrutivas sem validacao.
- **Idioma e Higiene Visual:** **PT-BR** obrigatorio em respostas, docstrings, documentacao tecnica, logs e mensagens de commit. **Proibido o uso de emojis** em qualquer artefato do repositorio.

---

## 2. Hard Gates (Inviolaveis)

Nenhuma entrega pode ser considerada concluida se violar qualquer uma das regras abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Pureza de Dominio e Aplicacao** | Nunca importar clientes HTTP, drivers de banco de dados ou frameworks externos em `app/src/domain/` ou `app/src/application/`. |
| **Silencio de Log no Nucleo** | Nunca emitir chamadas de log dentro de casos de uso (`application`) ou entidades de dominio (`domain`). |
| **Composition Root Exclusivo** | Nunca posicionar o composition root fora da camada `app/src/presentation/`. |
| **Segregacao de Runtime** | Nunca gravar ou versionar dados de runtime do jogo (`world`, `configs`, `mods`, `plugins`, `logs`, `database`) sob `app/src/`; manter estritamente em `app/runtime/`. |
| **Modularidade** | Nenhum arquivo Python em `app/src/**/*.py`, `app/tests/**/*.py`, `app/scripts/operations/*.py` ou `run.py` pode exceder o limite de **300 linhas**. |
| **Cobertura de Testes** | Cobertura **branch** de testes unitarios e de integracao estritamente igual a **100%** nas camadas `domain`, `application`, `infrastructure` e `presentation`. |
| **Integridade dos Analisadores** | Nunca rebaixar `fail-under` ou desativar temporariamente analisadores (Ruff, Mypy, Vulture, Pylint, Bandit, Pip-audit, Gitleaks, Trivy, Tfsec, Hadolint, TFLint, Actionlint, Kubeconform). |
| **Codigo Autoexplicativo** | Zero comentarios no codigo-fonte; clareza garantida exclusivamente por nomes semanticos e tipagem estrita. |
| **Protecao de Segredos e Binarios** | Nunca commitar arquivos `.env`, credenciais, tokens de API, segredos estaticos (`ARM_CLIENT_SECRET`) ou arquivos binarios `*.jar` de mods. |
| **Contrato de Commits** | Mensagens de commit exclusivamente em **PT-BR** com escopos pertencentes ao enum definido em `linters/commitlint.config.mjs` e corpo com linhas de ate **100 caracteres**. |
| **Ambiente de Execucao** | Todos os comandos e scripts devem rodar exclusivamente em **WSL Linux** (nunca CMD ou PowerShell nativo). |
| **Sincronizacao de Superficie** | Qualquer mudanca arquitetural, operacional ou de contrato exige atualizacao sincronizada em `AGENTS.md`, `.agents/`, `docs/` e `docs/agent-coverage.md` (`mcs-surface-sync.mdc`). |

---

## 3. Ambiente e Arquitetura de Software

- **Sistema e Shell:** **WSL Linux** obrigatorio para todos os comandos, automacoes e pipelines locais (nunca CMD ou PowerShell nativo).
- **Servidor de Jogo:** Minecraft **Forge 26.3 / Forge 66.0.6** baseado na imagem oficial `itzg/java25`, operando sem mods instalados por padrao.
- **Aplicacao Python (Sincronizador de JARs):** Arquitetura **Hexagonal (Ports & Adapters)** estrita, consumindo o manifesto canonico em `app/runtime/mods/mods-manifest.json`:
  - `app/src/domain/entities/`: Entidades, objetos de valor e servicos de dominio puros (`@dataclass(frozen=True)`). Zero imports externos e zero chamadas de log.
  - `app/src/application/ports/` e `app/src/application/use_cases/`: Contratos de saida (`typing.Protocol`) e casos de uso orquestrando fluxos sobre entidades e portas. Zero imports externos e zero chamadas de log.
  - `app/src/infrastructure/adapters/`: Adapters concretos de rede/HTTP (`requests`), mappers/DTOs (`modrinth_mapper.py`), persistencia (`LocalJarStore`), validacao SHA-256 e telemetria via `log_event`.
  - `app/src/presentation/cli/main.py` e `run.py`: Entrypoints CLI, parsing de argumentos e composition root exclusivo conectando `Settings`, adapters e use cases.
- **Segregacao de Dados de Jogo:** `app/runtime/{world,configs,mods,plugins,logs,database}` isola integralmente o estado mutavel e binarios do servidor, nunca cruzando para `app/src/`.
- **Orquestracao de Containers e Cloud:** **Docker Compose** para desenvolvimento local e **Azure AKS (Free tier)** provisionado via modulos **Terraform** (`infra/terraform/modules/`) com identidade federada **OIDC** para ambiente produtivo.
- **Entrypoints e Orquestrador de Qualidade:**
  - Execucao principal e sincronizacao: `python run.py sync-mods` e `make docker-sync-mods`.
  - Orquestrador de verificacoes: `app/scripts/operations/clean_workspace.py` (`--area` e `--stage`).

---

## 4. Contratos Arquiteturais, Runtime e Higiene de Codigo

### 4.1 Fronteiras Hexagonais e Observabilidade
- Dependencias apontam exclusivamente de fora para dentro (`presentation` / `infrastructure` -> `application` -> `domain`).
- Payloads externos (API Modrinth, JSON, disco) sao convertidos em DTOs internos ou mappers dedicados na camada `infrastructure` antes de instanciar entidades de dominio.
- Excecoes tecnicas de rede ou I/O (`requests.RequestException`, `json.JSONDecodeError`, `OSError`) sao tratadas nos adaptadores de `infrastructure` e convertidas em excecoes semanticas de aplicacao antes de atingir os casos de uso.
- A montagem de dependencias concretas (composition root) ocorre exclusivamente em `app/src/presentation/cli/main.py`.
- Registros de telemetria e log sao vetados em `domain` e `application`, utilizando exclusivamente `log_event` nas camadas externas (~3 eventos `INFO` no caminho feliz, mascaramento de URLs/segredos e sem dumps brutos em `INFO`) conforme `docs/engineering-logging.md` e `mcs-logging.mdc`.

### 4.2 Contrato de Manifesto e Isolamento de Runtime
- A resolucao e sincronizacao de JARs consome exclusivamente `app/runtime/mods/mods-manifest.json` (validando `project_id`, `version_id`, `filename`, `sha256` e unicidade de IDs).
- Todos os diretorios sob `app/runtime/` (`world`, `configs`, `mods`, `plugins`, `logs`, `database`) permanecem segregados do codigo-fonte em `app/src/`, e arquivos binarios `*.jar` de mods nunca sao versionados no Git.

### 4.3 Padrao de Codigo Limpo e Tipagem Estrita
- **Zero Comentarios:** Proibido inserir comentarios no codigo-fonte; a legibilidade deve emergir de nomes precisos, funcoes coesas dentro do teto de 300 linhas por arquivo e tipagem estrita validada por Mypy (`strict = true`).
- **Zero Emojis:** Proibido em codigo-fonte, logs, documentacao tecnica e mensagens de commit.

---

## 5. Engenharia, Testes e Portoes de Qualidade (Make & CI)

### 5.1 Matriz de Comandos (`Makefile`)

| Comando | Escopo e Efeito |
| :--- | :--- |
| `make app-install` | Valida e sincroniza dependencias no `.venv` WSL via `ensure-dev-env.sh` (hash SHA-256). |
| `make app-lint` | Executa Ruff, Vulture, Pylint, Hadolint e verificacoes estruturais em modo crash-first. |
| `make app-validate` | Executa Mypy (`strict = true`), TFLint e Kubeconform sobre schemas de infraestrutura. |
| `make app-security` | Executa Bandit, Pip-audit, Gitleaks, Trivy e Tfsec. |
| `make app-test` | Executa testes unitarios e de integracao exigindo 100% de cobertura branch. |
| `make app-build` | Executa compilacao de bytecode Python para validacao de sintaxe. |
| `make app-pre-commit-run` | Dispara toda a suite de verificacao em lote (`lint`, `security`, `test`, `validate`, `build`). |
| `make docker-sync-mods` | Executa o fluxo de sincronizacao de JARs conforme manifesto de mods. |
| `make docker-up` / `make docker-smoke` | Sobe o servidor Forge local via Compose e executa o smoke test de conectividade. |

### 5.2 Evidencia Obrigatoria de Qualidade
- Toda alteracao exige execucao das verificacoes pertinentes via `app/scripts/operations/clean_workspace.py` (`--area` e `--stage`) e dos alvos `make app-*`, atingindo **100% de cobertura branch** nas quatro camadas (`domain`, `application`, `infrastructure`, `presentation`) sem enfraquecer thresholds ou suprimir alertas de analisadores.

---

## Skills Globais e Economia de Tokens

Carregue as skills exclusivamente do catálogo global em `~/.gemini/config/skills/` ou `~/.codex/skills/`.

- Sempre ativas — `caveman`, `handoff`, `dispatching-parallel-agents`, `subagent-driven-development`, `using-superpowers`, `writing-plans`, `executing-plans`, `ddd-hexagonal-architect` e `zero-defect-quality-gate`.
- Desenvolvimento e verificação — `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `code-review`, `python-pro` e `pytest-skill`.
- Infraestrutura e CI — `docker-management`, `kubernetes-deployment`, `terraform-aws-modules`, `terraform-azure` e `github-actions-advanced`.

Mantenha a resposta objetiva, delegue buscas extensas e gates independentes quando aplicável e consolide o contexto antes de sessões longas. Consulte as regras do projeto para os contratos de Modrinth, RCON e Azure AKS.

---

## 6. Harness de Agentes (`.agents/`) e Roteamento de Contexto

O harness canonico e agnostico do projeto esta versionado em `.agents/` e estruturado em:

- **Regras (`.agents/rules/` — 18 essenciais):** `mcs-domain-pure.mdc`, `mcs-engineering.mdc`, `mcs-hexagonal.mdc`, `mcs-infra.mdc`, `mcs-llm-doctrine.mdc`, `mcs-logging.mdc`, `mcs-mods-sync.mdc`, `mcs-python-deps.mdc`, `mcs-repo-hygiene.mdc`, `mcs-runtime-data.mdc`, `mcs-scripts.mdc`, `mcs-senior-cicd.mdc`, `mcs-senior-cloud.mdc`, `mcs-senior-docker.mdc`, `mcs-senior-posture.mdc`, `mcs-senior-python.mdc`, `mcs-surface-sync.mdc`, `mcs-testing.mdc`.
- **Subagentes Especialistas (`.agents/agents/` — 14 canonicos):** `arquiteto-de-software-senior`, `engenheiro-de-software-senior`, `python-senior`, `devops-senior`, `devops-azure-senior`, `devops-docker-compose-senior`, `devops-github-actions-senior`, `devops-kubernetes-senior`, `devops-terraform-senior`, `ci-cd-senior`, `observabilidade-senior`, `logging-senior`, `qa-senior`, `testes-senior`.
- **Servidores MCP (`.agents/mcp.json` — 2 configurados):** `filesystem` (restrito a raiz `.`) e `context7` (consulta documental sem exposicao de segredos).
- **Referencias Complementares:** Matriz de cobertura em [`docs/agent-coverage.md`](docs/agent-coverage.md) e contrato arquitetural em [`prompt-model.md`](prompt-model.md).

### Matriz de Roteamento por Tarefa

| Tipo de Tarefa | Documentacao Primaria | Regras (`.agents/rules/`) | Skills globais | Subagente Recomendado |
| :--- | :--- | :--- | :--- | :--- |
| **Doutrina LLM / Governanca de Agentes** | `docs/llm-engineering-doctrine.md`, `prompt-model.md` | `mcs-llm-doctrine.mdc`, `mcs-engineering.mdc` | `verification-before-completion` | `qa-senior` |
| **Nova feature Python / Dominio / TDD** | `docs/arquitetura.md`, `docs/structure.md` | `mcs-hexagonal.mdc`, `mcs-domain-pure.mdc`, `mcs-testing.mdc` | `ddd-hexagonal-architect` + `test-driven-development` + `pytest-skill` | `engenheiro-de-software-senior` |
| **Design avancado / Refatoracao Python 3.13+** | `docs/engineering-python.md`, `docs/engineering-senior-bar.md` | `mcs-senior-python.mdc`, `mcs-senior-posture.mdc` | `ddd-hexagonal-architect` + `python-pro` + `test-driven-development` + `pytest-skill` | `engenheiro-de-software-senior` |
| **Testes automatizados / Cobertura branch** | `docs/engineering-python.md`, `docs/engineering-senior-bar.md` | `mcs-testing.mdc`, `mcs-senior-python.mdc` | `ddd-hexagonal-architect` + `test-driven-development` + `pytest-skill` + `zero-defect-quality-gate` | `engenheiro-de-software-senior` |
| **Sincronizacao de mods / Resolvers / Manifesto** | `docs/arquitetura.md`, `docs/configuration.md` | `mcs-mods-sync.mdc`, `mcs-runtime-data.mdc` | `ddd-hexagonal-architect` + `python-pro` | `engenheiro-de-software-senior` |
| **Logging e telemetria** | `docs/engineering-logging.md` | `mcs-logging.mdc`, `mcs-domain-pure.mdc` | `python-pro` + `code-review` | `engenheiro-de-software-senior` |
| **Scripts de automacao (`app/scripts/**`)** | `docs/operations.md`, `docs/structure.md` | `mcs-scripts.mdc`, `mcs-repo-hygiene.mdc` | `docker-management` + `kubernetes-deployment` + `zero-defect-quality-gate` | `engenheiro-de-software-senior` |
| **Docker / Dockerfile / Runtime / Bind mounts** | `docs/infra-docker.md`, `docs/structure.md` | `mcs-infra.mdc`, `mcs-senior-docker.mdc`, `mcs-runtime-data.mdc` | `docker-management` + `kubernetes-deployment` | `devops-senior` |
| **Azure AKS / Terraform / IaC / CI-CD** | `docs/architecture.md`, `docs/azure.md`, `docs/operations.md` | `mcs-senior-cloud.mdc`, `mcs-senior-cicd.mdc`, `mcs-infra.mdc` | `docker-management` + `kubernetes-deployment` + `terraform-aws-modules` + `terraform-azure` + `github-actions-advanced` | `devops-senior` |
| **Operacao AKS & Docker / RCON / Backup** | `docs/operations.md`, `docs/azure.md`, `docs/infra-docker.md` | `mcs-senior-cloud.mdc`, `mcs-infra.mdc`, `mcs-runtime-data.mdc` | `docker-management` + `kubernetes-deployment` | `devops-senior` |
| **Revisao de codigo / Auditoria QA** | `docs/engineering-senior-bar.md`, `docs/engineering-python.md` | `mcs-senior-posture.mdc`, `mcs-engineering.mdc`, `mcs-llm-doctrine.mdc` | `code-review` | `qa-senior` |
| **Pre-commit / Commitlint / Hooks locais** | `docs/engineering-python.md`, `docs/engineering-senior-bar.md` | `mcs-engineering.mdc`, `mcs-testing.mdc`, `mcs-surface-sync.mdc` | `zero-defect-quality-gate` | `qa-senior` |
| **Dependencias Python (`pyproject.toml` / `requirements`)** | `docs/engineering-python-deps.md` | `mcs-python-deps.mdc` | `python-pro` + `zero-defect-quality-gate` | `engenheiro-de-software-senior` |
| **Limpeza e remocao de codigo morto (`Vulture`)** | `docs/engineering-repo-hygiene.md` | `mcs-repo-hygiene.mdc` | `zero-defect-quality-gate` | `engenheiro-de-software-senior` |
| **Fechamento de tarefa e sincronizacao** | `docs/engineering-surface-sync.md`, `docs/agent-coverage.md` | `mcs-surface-sync.mdc` | `verification-before-completion` | `qa-senior` |

---

## 7. Protocolo de Execucao do Agente (Definition of Done)

Ao receber qualquer tarefa de codigo, configuracao, testes ou infraestrutura, execute obrigatoriamente na ordem:

1. **Diagnostico e Roteamento:** Identifique o tipo de tarefa na Matriz de Roteamento e leia o documento canonico em `docs/`, as regras em `.agents/rules/` e carregue apenas as skills globais pertinentes.
2. **Design Hexagonal:** Respeite o isolamento de `domain` e `application`, mantenha o composition root exclusivamente em `app/src/presentation/cli/main.py`, segregue dados sob `app/runtime/` e garanta o teto de **300 linhas** por arquivo Python.
3. **Implementacao Limpa:** Escreva codigo Python 3.13+ com tipagem estrita (`Mypy --strict`), **zero comentarios**, **zero emojis**, sem chamadas de log em `domain`/`application` e sem expor `.env`, credenciais ou binarios `*.jar`.
4. **Validacao e Coleta de Evidencias:** Execute via **WSL Linux** os gates aplicaveis (`make app-lint`, `make app-validate`, `make app-security`, `make app-test` com **100% de cobertura branch**, `make app-build` e `app/scripts/operations/clean_workspace.py`), coletando evidencias objetivas antes de encerrar.
5. **Sincronizacao e Commit:** Atualize `docs/`, `AGENTS.md`, `GEMINI.md`, `.agents/` e `docs/agent-coverage.md` conforme `mcs-surface-sync.mdc`, valide com `.venv/bin/pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py` e finalize com Conventional Commit em **PT-BR** (`tipo(escopo): descricao concisa`, corpo com linhas ate **100 caracteres**) usando escopo valido em `linters/commitlint.config.mjs`.
