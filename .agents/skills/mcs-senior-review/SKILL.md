---
name: mcs-senior-review
description: >-
  Executa auditoria senior e revisao de codigo/infraestrutura contra as diretrizes do MCS
  (arquitetura hexagonal, pureza do dominio, TDD 100%, seguranca Trivy/Gitleaks e commitlint).
  Use when asked to review changes, audit pull requests, or inspect code quality.
---

# Habilidade: mcs-senior-review — Minecraft Core Server

Habilidade operacional obrigatoria para auditoria tecnica aprofundada, revisao de Pull Requests e inspecao de alteracoes materiais em codigo Python, infraestrutura, pipelines e governanca de agentes no repositorio **Minecraft Core Server**. Governa a verificacao sistematica das fronteiras da **Arquitetura Hexagonal**, pureza do dominio, metricas de modularidade e cobertura branch, portoes de seguranca (**Trivy**, **Gitleaks**, **Bandit**, **Pip-audit**, **Tfsec**), conformidade com `commitlint` e sincronizacao da superficie de agentes, em conformidade com `AGENTS.md`, `docs/engineering-senior-bar.md`, `docs/arquitetura.md`, `docs/agent-coverage.md`, `.agents/rules/mcs-senior-posture.mdc`, `.agents/rules/mcs-hexagonal.mdc` e `.agents/rules/mcs-surface-sync.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Rigor Tecnico Baseado em Evidencias:** Nenhum parecer de revisao ou aprovacao de PR pode apoiar-se apenas em leitura visual; toda auditoria exige execucao verificavel dos portoes `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e da matriz de agentes no **WSL Linux**.
- **Inviolabilidade da Arquitetura Hexagonal:** A revisao inspeciona de forma estrita a direcao das dependencias (`presentation` / `infrastructure` -> `application` -> `domain`), garantindo pureza absoluta do dominio, desacoplamento via `typing.Protocol`, traducao de DTOs e falhas na borda da infraestrutura e centralizacao do Composition Root em `app/src/presentation/cli/main.py`.
- **Conformidade de Limites, Higiene e Cobertura:** Todo arquivo Python deve manter-se dentro do teto de **300 linhas**, sem comentarios explicativos, sem emojis em nenhum artefato do repositorio, sob tipagem `Mypy` (`strict = true`) e com **100% de cobertura branch**.
- **Protecao da Superficie de Governanca:** Alteracoes que impactem regras (`.agents/rules/`), skills (`.agents/skills/`), subagentes (`.agents/agents/`) ou documentos (`docs/`) devem estar integralmente sincronizadas em `AGENTS.md` e `docs/agent-coverage.md` e comprovadas por `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de auditoria rodam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em pareceres de revisao, documentacao e commits, com **zero emojis**.

---

## 2. Hard Gates de Revisao Tecnica e Auditoria (Inviolaveis)

Nenhuma revisao de codigo, infraestrutura ou Pull Request pode ser aprovada se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Pureza de `domain` e Isolamento de `application`** | `domain` usa apenas `stdlib`, sem bibliotecas externas, I/O ou logs; `application` orquestra logica pura via `typing.Protocol` sem importar `infrastructure` ou `presentation`. |
| **Fronteira de `infrastructure` e `presentation`** | `infrastructure` encapsula adaptadores concretos com conversao de payloads externos em DTOs internos antes de instanciar entidades e resiliencia de conexao; `presentation` concentra o Composition Root e parsing de argumentos CLI. |
| **Teto de 300 Linhas por Arquivo Python** | Nenhum arquivo em `app/src/**/*.py`, `app/tests/**/*.py`, `app/scripts/operations/*.py` ou `run.py` pode ultrapassar **300 linhas** de codigo. |
| **Zero Comentarios e Zero Emojis** | Proibida a presenca de comentarios explicativos no codigo-fonte e proibida a presenca de emojis em qualquer arquivo do repositorio. |
| **Cobertura Branch 100%** | Cobertura **branch** estritamente igual a **100%** nas quatro camadas (`domain`, `application`, `infrastructure`, `presentation`) sob `make app-test`. |
| **Aprovacao Integral dos Portoes Make (WSL)** | Execucao limpa sem falhas ou supressoes injustificadas (`# type: ignore`, `# noqa`, `# pragma: no cover`) em `make app-lint`, `make app-validate`, `make app-security` e `make app-test`. |
| **Seguranca de Infraestrutura e Segredos** | Zero falhas ou misconfigurations bloqueantes em **Trivy**, **Gitleaks**, **Tfsec**, **Bandit** e **Pip-audit**, mantendo autenticacao federada OIDC sem segredos estaticos. |
| **Sincronizacao de Agentes e Matriz** | Qualquer impacto em regras, skills, subagentes ou `docs/` refletido em `AGENTS.md` e `docs/agent-coverage.md`, validado por `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`. |
| **Conformidade Commitlint PT-BR** | Mensagens de commit aderentes ao padrao `tipo(escopo): assunto em letras minusculas` em **PT-BR**, com escopo valido de `linters/commitlint.config.mjs` e corpo com linhas de ate **100 caracteres**. |

---

## 3. Roteiro Operacional de Revisao Passo a Passo

Execute obrigatoriamente as quatro fases abaixo no terminal **WSL Linux** ao auditar alteracoes ou Pull Requests:

### Fase 1: Analise de Fronteiras Arquiteturais
1. Inspecione o grafo de importacoes e a separacao de responsabilidades entre as quatro camadas de `app/src/`:
   - **`domain`:** Verifique pureza estrita (apenas `stdlib`), imutabilidade (`@dataclass(frozen=True)`), ausencia de bibliotecas externas e ausencia de chamadas de I/O ou logging.
   - **`application`:** Verifique se os Use Cases orquestram logica pura apoiados exclusivamente por contratos abstratos (`typing.Protocol`) definidos em `ports/`, sem instanciar adaptadores nem emitir logs.
   - **`infrastructure`:** Verifique se os adaptadores concretos isolam payloads externos em DTOs internos antes de instanciar entidades de dominio, convertem excecoes tecnicas na borda, implementam resiliencia de conexao (`requests`) e utilizam `log_event` com mascaramento.
   - **`presentation`:** Verifique se o Composition Root (`app/src/presentation/cli/main.py`) e o parsing de argumentos CLI (`run.py`) apenas conectam `Settings`, adaptadores e casos de uso sem conter regras de negocio.

### Fase 2: Verificacao de Limites e Metricas
1. Verifique que nenhum arquivo Python modificado ou criado ultrapassa o teto de **300 linhas** de codigo.
2. Inspecione os arquivos alterados para confirmar ausencia total de comentarios explicativos no codigo-fonte e ausencia absoluta de emojis em qualquer arquivo (codigo, YAML, HCL, Markdown ou commits).
3. Confirme que a cobertura **branch** permanece estritamente em **100%** nas quatro camadas sob `make app-test`, sem uso paliativo de `# pragma: no cover`, `# type: ignore` ou `# noqa`.

### Fase 3: Auditoria de Seguranca e Gates
1. Execute no terminal **WSL Linux** toda a esteira crash-first de verificacao:
   ```bash
   make app-lint
   make app-validate
   make app-security
   make app-test
   ```
2. Confirme aprovacao completa de todos os portoes (`gates_python.py`, Ruff, Vulture, Pylint, Hadolint, Mypy `--strict`, Kubeconform, Bandit, Pip-audit, Gitleaks, Trivy, Tfsec e Pytest com 100% branch).
3. Verifique tambem a conformidade das mensagens de commit com `linters/commitlint.config.mjs` (formato `tipo(escopo): assunto em letras minusculas` em **PT-BR** e largura maxima de **100 caracteres** no corpo).

### Fase 4: Verificacao da Superficie de Agentes
1. Garanta que qualquer alteracao que impacte regras (`.agents/rules/`), skills (`.agents/skills/`), subagentes (`.agents/agents/`) ou documentacao (`docs/`) esteja devidamente refletida em `AGENTS.md` e `docs/agent-coverage.md`.
2. Execute no terminal **WSL Linux** o teste automatizado da matriz de cobertura de agentes:
   ```bash
   pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py
   ```

### Matriz Consolidada de Auditoria Senior

| Fase de Revisao | Foco da Inspecao | Evidencia / Comando Obrigatorio (WSL Linux) |
| :--- | :--- | :--- |
| **1. Fronteiras Arquiteturais** | Pureza de `domain`, ports em `application`, DTOs/resiliencia em `infrastructure` e Composition Root em `presentation`. | Revisao estrutural + `gates_python.py` via `make app-lint`. |
| **2. Limites e Metricas** | Teto de **300 linhas**, zero comentarios, zero emojis e **100% de cobertura branch**. | `make app-lint`, `make app-validate` e `make app-test`. |
| **3. Seguranca e Gates** | Analise estatica, vulnerabilidades, segredos, IaC/contêineres e `commitlint`. | `make app-lint`, `make app-validate`, `make app-security`, `make app-test`. |
| **4. Superficie de Agentes** | Sincronizacao entre `.agents/`, `docs/`, `AGENTS.md` e `docs/agent-coverage.md`. | `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer Pull Request ou alteracao que apresente:

1. Violacao de fronteira hexagonal (dependencia externa ou I/O em `domain`, importacao de `infrastructure`/`presentation` em `application`, payload bruto passando direto para entidade de dominio ou Composition Root fora de `presentation`).
2. Arquivo Python acima de **300 linhas**, presenca de comentarios no codigo-fonte, uso de emojis em qualquer arquivo ou supressoes paliativas (`# type: ignore`, `# noqa`, `# pragma: no cover`).
3. Falha em qualquer portao de `make app-lint`, `make app-validate`, `make app-security` ou queda da cobertura branch abaixo de **100%** em `make app-test`.
4. Alteracao em regras, skills, subagentes ou `docs/` sem atualizacao correspondente em `AGENTS.md` e `docs/agent-coverage.md`, ou com falha em `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`.
5. Commit fora do contrato Conventional Commits em **PT-BR** definido em `linters/commitlint.config.mjs`.

---

## 5. Fontes Canonicas e Protocolo de Parecer

Antes de emitir parecer de aprovacao ou solicitar ajustes, consulte `AGENTS.md`, `docs/engineering-senior-bar.md`, `docs/arquitetura.md`, `docs/agent-coverage.md`, `.agents/rules/mcs-senior-posture.mdc`, `.agents/rules/mcs-hexagonal.mdc` e `.agents/rules/mcs-surface-sync.mdc`. Registre no parecer final em **PT-BR** (sem emojis) os resultados objetivos obtidos no **WSL Linux** para `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`.