# Matriz de Cobertura do Agente de IA (100%)

Cada superficie arquitetural, funcional e operacional do servidor Minecraft possui cobertura formal composta por **documentacao tecnica + regra de governanca + habilidade operacional** (ou indicacao justificada de dispensa).

Ponto de entrada canônico do repositorio: [`AGENTS.md`](../AGENTS.md).
As regras e habilidades residem no harness canônico em [`.agents/`](../.agents/) e sao **estritamente versionadas** no Git.

## 1. Matriz de Cobertura de Superficies

| Superficie | Doc | Rule (`.agents/rules/`) | Skill (`.agents/skills/`) |
|---|---|---|---|
| Engenharia por camada | [Contrato do projeto](../AGENTS.md) | `engenharia-senior.mdc` | `validacao-por-camada` |
| Doutrina LLM | [llm-engineering-doctrine.md](llm-engineering-doctrine.md) | `mcs-llm-doctrine.mdc` | `mcs-surface-sync` |
| Engenharia / QA | [engineering-python.md](engineering-python.md) | `mcs-engineering.mdc` + `mcs-testing.mdc` | `mcs-precommit` |
| Hexagonal / Dominio | [arquitetura.md](arquitetura.md) + [structure.md](structure.md) | `mcs-hexagonal.mdc` + `mcs-domain-pure.mdc` | `mcs-hexagonal-tdd` |
| Testes / TDD | [engineering-python.md](engineering-python.md) | `mcs-testing.mdc` | `mcs-hexagonal-tdd` + `mcs-precommit` |
| Logging Semantico | [engineering-logging.md](engineering-logging.md) | `mcs-logging.mdc` | `mcs-logging-audit` |
| Sincronizacao de Mods | [arquitetura.md](arquitetura.md) + [configuration.md](configuration.md) | `mcs-mods-sync.mdc` | `mcs-mods-sync` |
| Runtime / Dados Forge | [structure.md](structure.md) + [infra-docker.md](infra-docker.md) | `mcs-runtime-data.mdc` | `mcs-infra-stack` |
| Infra Docker / AKS | [infra-docker.md](infra-docker.md) + [architecture.md](architecture.md) + [azure.md](azure.md) | `mcs-infra.mdc` | `mcs-infra-stack` + `mcs-ops-runbook` |
| Scripts e Operacoes | [operations.md](operations.md) + [structure.md](structure.md) | `mcs-scripts.mdc` | `mcs-ops-runbook` |
| Dependencias Python | [engineering-python-deps.md](engineering-python-deps.md) | `mcs-python-deps.mdc` | `mcs-python-deps` |
| Higiene de Repositorio | [engineering-repo-hygiene.md](engineering-repo-hygiene.md) | `mcs-repo-hygiene.mdc` | `mcs-repo-hygiene` |
| Fechamento e Superficie | [engineering-surface-sync.md](engineering-surface-sync.md) | `mcs-surface-sync.mdc` | `mcs-surface-sync` |
| Contrato e Scaffold | [prompt-model.md](../prompt-model.md) | `mcs-engineering.mdc` | `mcs-surface-sync` |
| Barra Senior (SW + Cloud Ops) | [engineering-senior-bar.md](engineering-senior-bar.md) | `mcs-senior-posture.mdc` + `mcs-senior-python.mdc` + `mcs-senior-docker.mdc` + `mcs-senior-cloud.mdc` + `mcs-senior-cicd.mdc` | `mcs-senior-software` + `mcs-senior-cloud-ops` + `mcs-senior-review` |

## 2. Mapeamento de Diretorios DDD ↔ Superficie

| Diretorio no Repositorio | Superficie Correspondente na Matriz |
|---|---|
| `app/src/domain/` | Hexagonal / Dominio |
| `app/src/application/` | Hexagonal / Dominio |
| `app/src/infrastructure/` | Sincronizacao de Mods + Logging Semantico |
| `app/src/presentation/` | Sincronizacao de Mods + Logging Semantico |
| `app/runtime/` | Runtime / Dados Forge |
| `infra/` | Infra Docker / AKS |
| `app/scripts/` | Scripts e Operacoes |
| `.agents/` | Fechamento e Superficie + Doutrina LLM + Barra Senior |
| `.agents/agents/` | Barra Senior (Subagentes Especializados) |
| `.github/` | Barra Senior (CI/CD) |

## 3. Mecanismo de Garantia e Enforcement

1. Validacao Automatizada por Teste: O teste de integridade em `app/tests/unit/infrastructure/test_agent_coverage_matrix.py` analisa este documento a cada execucao do Pytest, garantindo que nenhum documento, regra ou habilidade fique orfao ou deixe de existir.
2. Gates de Qualidade: Comandos `make app-lint`, `make app-validate`, `make app-security` e `make app-test`.
3. Orquestrador Central: Execucao unificada via `app/scripts/operations/clean_workspace.py`.
4. Rastreamento Git: Escopo de commitlint `llm` reservado exclusivamente para alteracoes no harness de agentes.

## Perfis de engenharia

O [catálogo em AGENTS.md](../AGENTS.md#perfis-e-fluxo-de-trabalho) relaciona responsabilidades e stacks locais. A [regra comum](../.agents/rules/engenharia-senior.mdc) e a [skill de validação](../.agents/skills/validacao-por-camada/SKILL.md) orientam a verificação por camada.

O [CI/CD-Senior](../.agents/agents/ci-cd-senior.md) verifica a paridade entre `make ci-local` e os jobs obrigatórios do GitHub Actions.

## Execução do CI local

Para executar uma única etapa do runner, use `make clean-workspace AREA=python STAGE=test`. O Makefile resolve o caminho do script no projeto.

Na raiz do projeto, execute `make ci-local` em WSL/Linux. Cada job remoto chama o mesmo alvo de área disponível no Makefile. Para reproduzir apenas o job Python, execute `make ci-python`. A variável `CI_PYTHON` permite indicar o executável do ambiente. O verificador de paridade bloqueia divergências entre o conjunto local e as dependências da publicação.

Use o ambiente Python do projeto e as ferramentas de `app/scripts/bash/gates-*.sh`. O gate de Docker constrói a imagem local e verifica o resultado com Trivy. Os gates de Kubernetes e Terraform validam os manifests e módulos. O deploy manual exige que a revisão selecionada e a tag de imagem correspondam ao commit aprovado.

Os alvos `app-lint`, `app-validate`, `app-security`, `app-test` e `app-build` chamam a mesma matriz de gates que os jobs do GitHub Actions. A matriz fica no `Makefile` e o contrato comum em `linters/quality.mk`. Uma etapa isolada pode ser executada com `make clean-workspace AREA=python STAGE=test`.

O hook de pre-commit executa `make ci-quality` em todo commit. O hook de commit-msg valida a mensagem. Use `make app-clean` para limpar o workspace explicitamente.

## Verificação entre repositórios

Na raiz do Minecraft, execute `python3 linters/verificar_harness_compartilhado.py` para comparar os arquivos comuns nos cinco checkouts irmãos. O script usa as cópias versionáveis deste repositório como referência e retorna falha quando encontra arquivos ausentes ou diferentes. Use `--workspace` se os checkouts estiverem em outro diretório.

O CI valida os commits e o título do PR com a configuração de Commitlint do repositório. Editar o título dispara uma nova verificação. O título precisa atender às regras de assunto, tipo e escopo. O corpo continua sujeito às regras próprias dos commits.
