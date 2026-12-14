# Matriz de Cobertura do Agente de IA (100%)

Cada superficie arquitetural, funcional e operacional do servidor Minecraft possui cobertura formal composta por **documentacao tecnica + regra de governanca + habilidade operacional** (ou indicacao justificada de dispensa).

Ponto de entrada canônico do repositorio: [`AGENTS.md`](../AGENTS.md).
As regras locais são versionadas no harness em [`.agents/`](../.agents/). A seção de skills globais em [`AGENTS.md`](../AGENTS.md#skills-globais-e-economia-de-tokens) declara o catálogo usado pela matriz.

## 1. Matriz de Cobertura de Superficies

| Superficie | Doc | Rule (`.agents/rules/`) | Skills globais |
|---|---|---|---|
| Engenharia por camada | [Contrato do projeto](../AGENTS.md) | `engenharia-senior.mdc` | `verification-before-completion` + `test-driven-development` + `systematic-debugging` |
| Doutrina LLM | [llm-engineering-doctrine.md](llm-engineering-doctrine.md) | `mcs-llm-doctrine.mdc` | `verification-before-completion` |
| Engenharia / QA | [engineering-python.md](engineering-python.md) | `mcs-engineering.mdc` + `mcs-testing.mdc` | `zero-defect-quality-gate` |
| Hexagonal / Dominio | [arquitetura.md](arquitetura.md) + [structure.md](structure.md) | `mcs-hexagonal.mdc` + `mcs-domain-pure.mdc` | `ddd-hexagonal-architect` + `test-driven-development` + `pytest-skill` |
| Testes / TDD | [engineering-python.md](engineering-python.md) | `mcs-testing.mdc` | `ddd-hexagonal-architect` + `test-driven-development` + `pytest-skill` + `zero-defect-quality-gate` |
| Logging Semantico | [engineering-logging.md](engineering-logging.md) | `mcs-logging.mdc` | `python-pro` + `code-review` |
| Sincronizacao de Mods | [arquitetura.md](arquitetura.md) + [configuration.md](configuration.md) | `mcs-mods-sync.mdc` | `ddd-hexagonal-architect` + `python-pro` |
| Runtime / Dados Forge | [structure.md](structure.md) + [infra-docker.md](infra-docker.md) | `mcs-runtime-data.mdc` | `docker-management` + `kubernetes-deployment` |
| Infra Docker / AKS | [infra-docker.md](infra-docker.md) + [architecture.md](architecture.md) + [azure.md](azure.md) | `mcs-infra.mdc` | `docker-management` + `kubernetes-deployment` |
| Scripts e Operacoes | [operations.md](operations.md) + [structure.md](structure.md) | `mcs-scripts.mdc` | `docker-management` + `kubernetes-deployment` |
| Dependencias Python | [engineering-python-deps.md](engineering-python-deps.md) | `mcs-python-deps.mdc` | `python-pro` + `zero-defect-quality-gate` |
| Higiene de Repositorio | [engineering-repo-hygiene.md](engineering-repo-hygiene.md) | `mcs-repo-hygiene.mdc` | `zero-defect-quality-gate` |
| Fechamento e Superficie | [engineering-surface-sync.md](engineering-surface-sync.md) | `mcs-surface-sync.mdc` | `verification-before-completion` |
| Contrato e Scaffold | [prompt-model.md](../prompt-model.md) | `mcs-engineering.mdc` | `verification-before-completion` |
| Barra Senior (SW + Cloud Ops) | [engineering-senior-bar.md](engineering-senior-bar.md) | `mcs-senior-posture.mdc` + `mcs-senior-python.mdc` + `mcs-senior-docker.mdc` + `mcs-senior-cloud.mdc` + `mcs-senior-cicd.mdc` | `ddd-hexagonal-architect` + `python-pro` + `docker-management` + `kubernetes-deployment` + `terraform-aws-modules` + `terraform-azure` + `github-actions-advanced` + `code-review` |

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

1. Validacao Automatizada por Teste: O teste de integridade em `app/tests/unit/infrastructure/test_agent_coverage_matrix.py` analisa este documento a cada execucao do Pytest, conferindo documentos, regras, subagentes e declarações de skills em `AGENTS.md`. Para verificar também a instalação local, execute com `AGENT_GLOBAL_SKILLS_DIR="$HOME/.gemini/config/skills"`. O CI usa a validação portável com a variável ausente.
2. Gates de Qualidade: Comandos `make app-lint`, `make app-validate`, `make app-security` e `make app-test`.
3. Orquestrador Central: Execucao unificada via `app/scripts/operations/clean_workspace.py`.
4. Rastreamento Git: Escopo de commitlint `llm` reservado exclusivamente para alteracoes no harness de agentes.

## Perfis de engenharia

O [catálogo em AGENTS.md](../AGENTS.md#perfis-e-fluxo-de-trabalho) relaciona responsabilidades e stacks locais. A [regra comum](../.agents/rules/engenharia-senior.mdc) e as skills globais de verificação orientam a verificação por camada.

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
