---
name: mcs-surface-sync
description: >-
  Fecha tarefas materiais sincronizando documentacao tecnica, regras, skills, matriz de agentes
  e executando a esteira de verificacao no WSL antes do commit. Use when finishing a feature,
  closing a task, or preparing a PR.
---

# Habilidade: mcs-surface-sync — Minecraft Core Server

Habilidade operacional obrigatoria para encerramento de tarefas materiais, revisao de impacto cruzado e sincronizacao integral entre codigo, infraestrutura, documentacao tecnica e harness de agentes no repositorio **Minecraft Core Server**. Governa o mapeamento de superficies afetadas em `docs/agent-coverage.md`, a atualizacao coordenada de `docs/`, `.agents/rules/*.mdc`, `.agents/skills/*/SKILL.md` e `AGENTS.md`, a execucao do teste automatizado da matriz de agentes, a aprovacao nos portoes de qualidade no **WSL Linux** e a formatacao de Conventional Commits em **PT-BR** (incluindo o escopo `llm` para mudancas restritas ao harness de IA), em conformidade com `AGENTS.md`, `docs/engineering-surface-sync.md`, `docs/agent-coverage.md`, `.agents/rules/mcs-surface-sync.mdc`, `.agents/rules/mcs-llm-posture.mdc` e `.agents/skills/mcs-precommit`.

---

## 1. Identidade, Autoridade e Principios

- **Fechamento Atomico e Rastreavel:** Nenhuma entrega material em codigo, infraestrutura, documentacao ou governanca de IA pode ser encerrada sem sincronizar todas as superficies impactadas no mesmo ciclo de trabalho.
- **Mapa Canonico de Cobertura (`docs/agent-coverage.md`):** Toda avaliacao de impacto parte da consulta a `docs/agent-coverage.md` para identificar quais documentos, regras e skills correspondem aos caminhos modificados no `git diff`.
- **Sincronizacao Bidirecional de Governanca:** Alteracoes de comportamento ou contrato de dominio atualizam `docs/`, enquanto alteracoes de regras ou procedimentos de agentes atualizam `.agents/rules/*.mdc`, `.agents/skills/*/SKILL.md`, `AGENTS.md` e `docs/agent-coverage.md`.
- **Validacao Automatizada da Matriz e Portoes Make:** A integridade estrutural do harness de agentes e comprovada por `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py`, seguida pela aprovacao integral de `make app-lint`, `make app-validate`, `make app-security` e `make app-test` no **WSL Linux**.
- **Disciplina de Versionamento em PT-BR:** Todo commit obedece ao contrato `tipo(escopo): descricao concisa` em **PT-BR**, com linha em branco separadora, corpo detalhado com linhas de ate **100 caracteres** e escopo `llm` sempre que a mudanca for restrita ao harness de IA.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de verificacao, limpeza e Git executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** no codigo-fonte e **zero emojis**.

---

## 2. Hard Gates de Fechamento e Sincronizacao (Inviolaveis)

Nenhuma tarefa, feature ou Pull Request pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Mapeamento via `docs/agent-coverage.md`** | Consultar `docs/agent-coverage.md` contra o `git diff` para identificar todos os documentos, regras e skills vinculados aos arquivos alterados. |
| **Sincronizacao Documental (`docs/`)** | Atualizar o documento correspondente em `docs/` sempre que um comportamento, contrato de dominio ou topologia de infraestrutura for alterado. |
| **Sincronizacao do Harness (`.agents/` e `AGENTS.md`)** | Atualizar `.agents/rules/*.mdc`, `.agents/skills/*/SKILL.md`, `AGENTS.md` e `docs/agent-coverage.md` sempre que regras, skills, subagentes ou roteamentos forem criados ou modificados. |
| **Teste Automatizado da Matriz** | Executar `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py` no **WSL Linux** confirmando integridade total entre arquivos do harness, `AGENTS.md` e `docs/agent-coverage.md`. |
| **Aprovacao dos Portoes de Qualidade** | Executar `make app-lint`, `make app-validate`, `make app-security` e `make app-test` no **WSL Linux** com aprovacao limpa e **100% de cobertura branch**. |
| **Higiene Pre-Commit (`clean_workspace.py`)** | Executar `python app/scripts/operations/clean_workspace.py --stage clean` e confirmar `git status` livre de residuos temporarios (`_tmp*`, `.coverage`, `__pycache__`, `.pytest_cache`). |
| **Conventional Commit PT-BR e Escopo `llm`** | Formatar o commit como `tipo(escopo): descricao concisa` em **PT-BR**, seguido de linha em branco e corpo com linhas de ate **100 caracteres**, adotando o escopo `llm` quando restrito ao harness de IA. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos no codigo-fonte e proibido o uso de emojis em documentos, regras, skills ou mensagens de commit. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as cinco etapas abaixo no terminal **WSL Linux** antes de persistir qualquer commit:

### Etapa 1: Mapeamento de Superficies Afetadas
1. Inspecione os arquivos modificados no workspace (`git status` e `git diff --name-only`).
2. Consulte `docs/agent-coverage.md` para identificar com precisao quais documentos em `docs/`, regras em `.agents/rules/*.mdc` e habilidades em `.agents/skills/*/SKILL.md` correspondem aos arquivos alterados no diff.

### Etapa 2: Sincronizacao de Documentacao e Regras
1. Se um comportamento funcional, interface CLI ou contrato de dominio mudou, atualize o documento correspondente em `docs/`.
2. Se uma nova regra de governanca, subagente ou procedimento operacional foi criado ou alterado, atualize o arquivo correspondente em `.agents/rules/*.mdc` ou `.agents/skills/*/SKILL.md`.
3. Atualize `AGENTS.md` e a matriz de rastreabilidade em `docs/agent-coverage.md` para refletir fielmente o estado atual do repositorio.

### Etapa 3: Execucao de Teste Automatizado da Matriz
1. Execute no terminal **WSL Linux** o teste unitario de integridade da matriz de cobertura de agentes:
   ```bash
   pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py
   ```
2. Confirme que nenhuma regra, skill, subagente ou documento ficou orfao ou divergente entre `.agents/`, `AGENTS.md` e `docs/agent-coverage.md`.

### Etapa 4: Execucao dos Portoes de Qualidade
1. Execute no terminal **WSL Linux** a suite completa de verificacoes na ordem crash-first:
   ```bash
   make app-lint
   make app-validate
   make app-security
   make app-test
   ```
2. Confirme aprovacao integral sem alertas de estilo, tipagem `Mypy --strict`, vulnerabilidades ou quedas na cobertura **branch** de **100%**, executando em seguida `python app/scripts/operations/clean_workspace.py --stage clean`.

### Etapa 5: Formatacao da Mensagem de Commit
1. Prepare a mensagem de commit respeitando rigorosamente o contrato Conventional Commits em **PT-BR** (`linters/commitlint.config.mjs`):
   - Cabecalho: `tipo(escopo): descricao concisa` (em letras minusculas, **PT-BR**, incluindo `[skip-cd]` quando aplicavel).
   - Separacao: linha estritamente em branco apos o cabecalho.
   - Corpo detalhado: explicacao objetiva da mudanca em **PT-BR**, garantindo que nenhuma linha ultrapasse **100 caracteres**.
2. Utilize obrigatoriamente o escopo `llm` quando a alteracao for restrita ao harness de IA (`.agents/rules/`, `.agents/skills/`, `.agents/agents/`, `AGENTS.md` e `docs/agent-coverage.md`).

### Matriz Consolidada de Fechamento

| Etapa | Artefato / Comando Canonico (WSL Linux) | Objetivo de Verificacao |
| :--- | :--- | :--- |
| **1. Mapeamento** | `docs/agent-coverage.md` + `git diff --name-only` | Identificar todas as superficies documentais e de governanca vinculadas ao diff. |
| **2. Sincronizacao** | `docs/`, `.agents/rules/*.mdc`, `.agents/skills/*/SKILL.md`, `AGENTS.md` | Eliminar drift entre implementacao, documentacao tecnica e instrucoes de agentes. |
| **3. Matriz de Agentes** | `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py` | Validar programaticamente a cobertura e consistencia do harness em `docs/agent-coverage.md`. |
| **4. Portoes Make** | `make app-lint`, `make app-validate`, `make app-security`, `make app-test` | Garantir conformidade estatica, seguranca, teto de **300 linhas** e **100% branch**. |
| **5. Commit PT-BR** | `tipo(escopo): descricao concisa` (corpo com linhas <= **100 caracteres**) | Persistir historico valido no `commitlint`, usando escopo `llm` para alteracoes de harness. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer fechamento de tarefa ou Pull Request que apresente:

1. Alteracao de contrato funcional ou arquitetural sem atualizacao correspondente em `docs/`.
2. Criacao ou modificacao em `.agents/rules/*.mdc`, `.agents/skills/*/SKILL.md` ou `.agents/agents/*.md` sem atualizacao sincronizada de `AGENTS.md` e `docs/agent-coverage.md`.
3. Encerramento sem execucao aprovada de `pytest app/tests/unit/infrastructure/test_agent_coverage_matrix.py` ou sem aprovacao integral de `make app-lint`, `make app-validate`, `make app-security` e `make app-test`.
4. Commit restrito ao harness de IA utilizando escopo generico em vez de `llm`, assunto fora de **PT-BR** ou linhas do corpo ultrapassando **100 caracteres**.
5. Workspace com residuos temporarios (`_tmp*`, `.coverage`, `__pycache__`, `.pytest_cache`) ou presenca de emojis em qualquer arquivo ou mensagem de commit.

---

## 5. Fontes Canonicas e Protocolo de Encerramento

Antes de finalizar qualquer tarefa material ou preparar um PR, consulte `AGENTS.md`, `docs/engineering-surface-sync.md`, `docs/agent-coverage.md`, `linters/commitlint.config.mjs` e `.agents/rules/mcs-surface-sync.mdc`. Ao concluir todas as cinco etapas no **WSL Linux**:

1. Verifique `git status` e `git diff` confirmando que codigo, `docs/`, `.agents/`, `AGENTS.md` e `docs/agent-coverage.md` estao sincronizados e sem residuos temporarios.
2. Execute `git commit` em **PT-BR** aderente a `linters/commitlint.config.mjs` (adotando `tipo(llm): descricao concisa` quando restrito ao harness de IA, com corpo detalhado de linhas ate **100 caracteres**).