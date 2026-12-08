---
name: mcs-precommit
description: >-
  Executa, diagnostica e corrige falhas nos hooks de pre-commit e commitlint locais.
  Garante que todo commit respeite a esteira de verificacoes em lote antes de ser persistido.
  Use when git commit fails, pre-commit hooks report errors, or testing pre-commit batch runs.
---

# Habilidade: mcs-precommit — Minecraft Core Server

Habilidade operacional obrigatoria para execucao, diagnostico e remediacao de falhas nos hooks de `pre-commit` e na validacao de mensagens via `commitlint` no repositorio **Minecraft Core Server**. Governa a verificacao em lote dos arquivos rastreados antes da persistencia no historico Git, a aplicacao controlada de autocorrecao de estilo com Ruff e o cumprimento estrito do contrato de Conventional Commits em **PT-BR** definido em `linters/commitlint.config.mjs`, em conformidade com `AGENTS.md`, `docs/engineering-senior-bar.md`, `docs/engineering-surface-sync.md`, `.agents/rules/mcs-surface-sync.mdc` e `.agents/rules/mcs-llm-posture.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Portao Unificado Antes do Commit:** Todo commit passa pela esteira orquestrada `make app-pre-commit-run` no **WSL Linux**, que aciona em lote os estagios `lint`, `security`, `test`, `validate` e `build` sobre os arquivos rastreados, impedindo a entrada de codigo fora do padrao no controle de versao.
- **Remediacao na Causa Raiz (Proibicao de `--no-verify`):** Falhas apontadas pelos hooks devem ser diagnosticadas e corrigidas na origem (formatacao, tipagem, cobertura, seguranca ou estrutura da mensagem de commit); contornar ganchos com `git commit --no-verify` e estritamente proibido.
- **Autocorrecao Deterministica com Ruff:** Divergencias de formatacao ou regras autocorrigiveis de lint em Python sao resolvidas via `ruff check --fix` e `ruff format` sobre `app/src`, `app/tests`, `app/scripts` e `run.py`, seguidas de nova validacao completa.
- **Contrato Estrito de Conventional Commits em PT-BR:** Toda mensagem de commit obedece ao formato `tipo(escopo): assunto em letras minusculas`, seguido de linha em branco e corpo explicativo em **PT-BR** com no maximo **100 caracteres** por linha, utilizando exclusivamente os escopos homologados em `linters/commitlint.config.mjs`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de verificacao e Git rodam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em mensagens e documentacao, **zero comentarios** adicionados ao codigo-fonte e **zero emojis**.

---

## 2. Hard Gates de Pre-Commit e Commitlint (Inviolaveis)

Nenhum commit ou remediacao de hook pode ser considerado concluido se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Execucao em Lote (`make app-pre-commit-run`)** | Validar todos os arquivos rastreados no **WSL Linux** via `make app-pre-commit-run`, cobrindo de forma orquestrada os estagios `lint`, `security`, `test`, `validate` e `build`. |
| **Proibicao de Bypass (`--no-verify`)** | Expressamente proibido utilizar `git commit --no-verify` ou desativar hooks/regras para forcar a gravacao de commits com falhas pendentes. |
| **Autocorrecao Controlada (Ruff)** | Falhas de estilo/formatacao Python devem ser corrigidas via `ruff check --fix app/src app/tests app/scripts run.py` e `ruff format app/src app/tests app/scripts run.py`, sem inserir `# noqa` ou `# type: ignore`. |
| **Cabecalho Conventional Commit PT-BR** | O cabecalho do commit deve seguir rigorosamente `tipo(escopo): assunto em letras minusculas`, redigido em **PT-BR** e sem ponto final ou emojis. |
| **Escopo Homologado (`commitlint.config.mjs`)** | O escopo do commit deve pertencer estritamente ao enum definido em `linters/commitlint.config.mjs`: `all`, `application`, `config`, `deps`, `docker`, `domain`, `infra`, `llm`, `mods`, `presentation`, `release`, `repo`, `runtime`, `scripts`, `test`, `tools`. |
| **Estrutura e Largura do Corpo do Commit** | Exigir linha em branco separando o cabecalho do corpo explicativo e limitar cada linha do corpo do commit a no maximo **100 caracteres**. |
| **Integridade de Cobertura e Limite de Linhas** | Mesmo apos autocorrecoes de formatacao, manter **100% de cobertura branch** (`make app-test`) e o teto de **300 linhas** por arquivo Python. |

---

## 3. Procedimento Operacional Passo a Passo (Diagnostico e Resolucao)

Execute obrigatoriamente as tres etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Execucao de Verificacao em Lote
1. Rode toda a suite de hooks em todos os arquivos rastreados no terminal **WSL Linux**:
   ```bash
   make app-pre-commit-run
   ```
2. Observe o diagnostico de cada estagio acionado pela esteira (`lint`, `security`, `test`, `validate` e `build`) para identificar exatamente qual hook reportou falha.

### Etapa 2: Resolucao de Falhas de Formatacao e Estilo
1. Quando o hook do **Ruff** falhar por ordenacao de imports, regras de estilo ou formatacao, execute os comandos de autocorrecao sobre todo o escopo Python:
   ```bash
   ruff check --fix app/src app/tests app/scripts run.py
   ruff format app/src app/tests app/scripts run.py
   ```
2. Reavalie se restam apontamentos nao autocorrigiveis (como `Mypy --strict`, `Pylint`, `Vulture`, `Bandit`, `Hadolint`, `Actionlint`, `Tfsec` ou cobertura branch abaixo de **100%**) e corrija a causa raiz no codigo ou nos testes antes de tentar novo commit.

### Etapa 3: Resolucao de Falhas de Commitlint
1. Formate a mensagem de commit respeitando rigorosamente a estrutura exigida pelo `commitlint`:
   - Primeira linha: `tipo(escopo): assunto em letras minusculas` (em **PT-BR**, incluindo `[skip-cd]` quando aplicavel a commits puramente documentais ou de metadados de infraestrutura).
   - Segunda linha: estritamente em branco.
   - Corpo explicativo: paragrafos ou itens em **PT-BR** em que nenhuma linha ultrapasse **100 caracteres**.
2. Utilize exclusivamente um dos escopos permitidos em `linters/commitlint.config.mjs`:
   - `all`, `application`, `config`, `deps`, `docker`, `domain`, `infra`, `llm`, `mods`, `presentation`, `release`, `repo`, `runtime`, `scripts`, `test`, `tools`.

### Matriz de Diagnostico e Remediacao Rapida

| Origem da Falha | Sintoma Tipico no Hook | Acao Corretiva Canonica no WSL Linux |
| :--- | :--- | :--- |
| **Ruff (Lint / Format)** | Erros de formatacao, imports desordenados ou regras PEP/estilo. | Executar `ruff check --fix app/src app/tests app/scripts run.py` e `ruff format app/src app/tests app/scripts run.py`. |
| **Analise Estatica / Seguranca / Testes** | Falha nos estagios `lint` (Pylint, Vulture, Hadolint), `security` (Bandit, Pip-audit, Gitleaks, Trivy, Tfsec), `validate` (Mypy, Kubeconform) ou `test` (branch coverage). | Corrigir a causa raiz na camada correspondente e revalidar via `make app-pre-commit-run`. |
| **Commitlint (Cabecalho / Escopo)** | Assunto com letra maiuscula inicial ou escopo ausente/invalido. | Ajustar para `tipo(escopo): assunto em letras minusculas` usando apenas escopos de `linters/commitlint.config.mjs`. |
| **Commitlint (Corpo / Largura)** | Ausencia de linha em branco apos o cabecalho ou linha do corpo acima de **100 caracteres**. | Inserir linha em branco separadora e quebrar linhas do corpo para ficarem abaixo de **100 caracteres**. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer tentativa de commit ou resolucao que apresente:

1. Uso de `git commit --no-verify` para ignorar falhas dos hooks de `pre-commit` ou `commitlint`.
2. Adicao de supressoes como `# noqa`, `# type: ignore` ou `# pragma: no cover` para silenciar erros apos execucao de `make app-pre-commit-run`.
3. Cabecalho de commit com letras maiusculas no assunto, em idioma diferente de **PT-BR**, com emojis ou utilizando escopo fora da lista `all`, `application`, `config`, `deps`, `docker`, `domain`, `infra`, `llm`, `mods`, `presentation`, `release`, `repo`, `runtime`, `scripts`, `test`, `tools`.
4. Corpo de commit sem linha em branco separadora ou contendo qualquer linha com mais de **100 caracteres**.
5. Presenca de artefatos temporarios (`_tmp*`, `.coverage`, `__pycache__`, `.pytest_cache`)