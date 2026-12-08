---
name: mcs-logging-audit
description: >-
  Audita e refatora a telemetria e o logging semantico da aplicacao. Assegura o uso
  exclusivo de log_event, mascara dados sensiveis e evita poluicao de logs em nivel INFO.
  Use when reviewing log statements, sanitizing URLs/tokens, or adjusting event logging.
---

# Habilidade: mcs-logging-audit — Minecraft Core Server

Habilidade operacional obrigatoria para auditoria, saneamento e refatoracao da telemetria e do logging semantico no repositorio **Minecraft Core Server**. Governa a inspecao de isolamento do nucleo hexagonal, o uso exclusivo da interface `log_event(logger, level, event, **fields)`, o mascaramento de URLs e credenciais, o controle de volume em nivel `INFO` e a validacao automatizada da captura de eventos, em conformidade com `AGENTS.md`, `docs/engineering-logging.md`, `.agents/rules/mcs-logging.mdc`, `.agents/rules/mcs-domain-pure.mdc` e `.agents/rules/mcs-hexagonal.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Interface Unica de Telemetria (`log_event`):** Toda emissao de log na aplicacao utiliza exclusivamente `log_event(logger, level, event, **fields)`, garantindo estrutura deterministica e auditavel em producao.
- **Silencio Absoluto no Nucleo (`domain` e `application`):** Entidades de dominio (`app/src/domain/`) e casos de uso (`app/src/application/`) nao importam `logging` nem emitem eventos; toda telemetria fica confinada aos adaptadores de `app/src/infrastructure/` e a camada `app/src/presentation/`.
- **Mascaramento Rigoroso de Segredos e URLs:** Tokens de autorizacao, chaves de API e URLs contendo credenciais ou parametros de query sao obrigatoriamente sanitizados antes de compor qualquer campo de telemetria.
- **Economia de Saida no Caminho Feliz (~3 Linhas `INFO`):** O fluxo nominal de sincronizacao de mods emite apenas cerca de **3 mensagens** em nivel `INFO` (`mods.sync.started`, `mods.sync.completed` e fechamento de ciclo), relegando payloads detalhados a `DEBUG` ou eliminando-os.
- **Disciplina de Rastreamento de Erros:** `exc_info=True` permanece restrito ao nivel `DEBUG`, enquanto `WARNING` e `ERROR` registram apenas mensagens estruturadas e seguras.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de busca, refatoracao e testes executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** no codigo-fonte e **zero emojis** em qualquer artefato.

---

## 2. Hard Gates de Auditoria de Logging (Inviolaveis)

Nenhuma auditoria ou alteracao de telemetria pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Ausencia de `logging` no Nucleo** | Execucao de `grep -rn "logging" app/src/domain/ app/src/application/` deve retornar zero ocorrencias; qualquer registro encontrado deve ser removido e movido para `infrastructure/` ou `presentation/`. |
| **Uso Exclusivo de `log_event`** | Toda emissao de telemetria em `app/src/infrastructure/` e `app/src/presentation/` deve utilizar `log_event(logger, level, event, **fields)`, proibindo `print(...)` ou chamadas soltas ao logger. |
| **Mascaramento de URLs e Credenciais** | URLs com credenciais ou parametros de query, tokens de autorizacao e chaves de API nunca podem ser enviados em texto claro aos campos de telemetria. |
| **Orcamento de ~3 Eventos `INFO` no Happy Path** | O caminho feliz da sincronizacao de mods deve emitir apenas cerca de **3 mensagens** em nivel `INFO`: inicio (`mods.sync.started`), progresso/sumario (`mods.sync.completed`) e fechamento de ciclo. |
| **Bloqueio de Dumps Brutos em `INFO`** | Dumps de manifesto JSON bruto, respostas HTTP completas da API Modrinth ou cabecalhos HTTP devem ser restritos a `DEBUG` ou eliminados. |
| **Restricao de `exc_info=True`** | `exc_info=True` deve ser usado exclusivamente em nivel `DEBUG`; niveis `WARNING` e `ERROR` registram apenas a mensagem de erro estruturada. |
| **Validacao Automatizada (`test_cli.py`)** | Execucao aprovada de `pytest app/tests/unit/presentation/test_cli.py` e cobertura **branch** mantida em **100%** sob `make app-test`. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios no codigo-fonte e proibido o uso de emojis em mensagens de log, eventos ou commits. |

---

## 3. Procedimento Operacional de Auditoria Passo a Passo

Execute obrigatoriamente as quatro etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Inspecao de Chamadas no Nucleo
1. Execute uma busca recursiva por importacoes ou referencias a `logging` nas camadas internas (`domain` e `application`):
   ```bash
   grep -rn "logging" app/src/domain/ app/src/application/
   ```
2. Confirme que nenhuma ocorrencia existe. Caso encontre qualquer chamada ou importacao, remova-a imediatamente do nucleo e transfira a responsabilidade de observabilidade para os adaptadores de `app/src/infrastructure/` ou para `app/src/presentation/`.

### Etapa 2: Verificacao de Mascaramento de Segredos
1. Inspecione todas as chamadas a `log_event` em `app/src/infrastructure/` e `app/src/presentation/`.
2. Garanta que URLs contendo credenciais ou parametros de query sejam sanitizadas antes do registro, nunca sendo impressas diretamente nos logs.
3. Certifique-se de que nenhum token de autenticacao, senha RCON ou chave de API seja enviado aos campos `**fields` de telemetria.

### Etapa 3: Validacao do Volume de Informacoes
1. Audite o fluxo principal (happy path) da sincronizacao de mods para assegurar que sejam emitidas apenas cerca de **3 mensagens** em nivel `INFO`:
   - Evento de inicio (`mods.sync.started`).
   - Evento de progresso/sumario (`mods.sync.completed`).
   - Evento de fechamento de ciclo.
2. Elimine dumps de manifesto JSON bruto, corpos completos de respostas HTTP ou cabecalhos em nivel `INFO`, restringindo detalhes diagnosticos estritamente ao nivel `DEBUG` (com dados sensiveis mascarados) ou removendo-os.

### Etapa 4: Testes de Telemetria
1. Execute no **WSL Linux** a suite unitaria de telemetria e CLI para validar a captura, estrutura e nivel dos eventos emitidos:
   ```bash
   pytest app/tests/unit/presentation/test_cli.py
   ```
2. Confirme que todos os cenarios de emissao esperada, mascaramento e silencio do nucleo passam sem alertas.

### Matriz de Conformidade de Eventos no Caminho Feliz

| Ordem | Marco do Ciclo | Nivel | Identificador / Padrao Canonico | Conteudo Permitido |
| :--- | :--- | :--- | :--- | :--- |
| **1** | Inicio da sincronizacao | `INFO` | `mods.sync.started` | Metadados resumidos e seguros da execucao, sem segredos ou query strings. |
| **2** | Progresso e sumario da acao | `INFO` | `mods.sync.completed` | Contadores consolidados de mods processados/atualizados, sem dump JSON bruto. |
| **3** | Encerramento da execucao | `INFO` | Evento de fechamento de ciclo | Status final resumido da operacao CLI. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer alteracao ou auditoria que apresente:

1. Qualquer ocorrencia de `logging` ou `log_event` dentro de `app/src/domain/` ou `app/src/application/`.
2. Chamadas diretas a `logger.info(...)`, `logger.error(...)` ou `print(...)` contornando `log_event(logger, level, event, **fields)`.
3. Registro de URLs completas com parametros de query ou credenciais, tokens de autorizacao ou chaves de API em campos de telemetria.
4. Mais de ~3 mensagens `INFO` no fluxo nominal de sincronizacao de mods, ou dumps de manifesto JSON bruto / respostas HTTP completas em nivel `INFO`.
5. Uso de `exc_info=True` fora do nivel `DEBUG`, ausencia de validacao em `pytest app/tests/unit/presentation/test_cli.py` ou queda da cobertura branch abaixo de **100%**.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de auditar ou refatorar registros de telemetria, consulte `AGENTS.md`, `docs/engineering-logging.md`, `.agents/rules/mcs-logging.mdc`, `.agents/rules/mcs-domain-pure.mdc` e `.agents/rules/mcs-hexagonal.mdc`. Ao concluir no **WSL Linux**:

1. Execute `grep -rn "logging" app/src/domain/ app/src/application/` confirmando saida vazia e `pytest app/tests/unit/presentation/test_cli.py`.
2. Execute a cadeia completa `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e `make app-build`, confirmando **100% de cobertura branch**.
3. Execute `python app/scripts/operations/clean_workspace.py --stage clean`, verifique `git status`, sincronize `docs/engineering-logging.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.