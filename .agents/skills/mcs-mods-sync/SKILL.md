---
name: mcs-mods-sync
description: >-
  Altera, valida e soluciona problemas no processo de sincronizacao de mods Forge.
  Gerencia o manifesto JSON, resolucao de dependencias no Modrinth, validacao de hashes SHA-256
  e integracao com a CLI. Use when editing mods-manifest.json, mod resolvers, or LocalJarStore.
---

# Habilidade: mcs-mods-sync — Minecraft Core Server

Habilidade operacional obrigatoria para edicao, validacao, execucao e diagnostico do pipeline de sincronizacao de mods Forge (**Minecraft 26.3 / Forge 66.0.6**) no repositorio **Minecraft Core Server**. Governa a manutencao declarativa de `app/runtime/mods/mods-manifest.json`, a resolucao de artefatos na API Modrinth, a persistencia segura via `LocalJarStore`, a verificacao criptografica **SHA-256** e a integracao com o comando CLI `python run.py sync-mods`, em conformidade com `AGENTS.md`, `docs/configuration.md`, `.agents/rules/mcs-mod-sync.mdc`, `.agents/rules/mcs-runtime-data.mdc`, `.agents/rules/mcs-logging.mdc` e `.agents/rules/mcs-hexagonal.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Manifesto Declarativo como Fonte Unica da Verdade:** O arquivo `app/runtime/mods/mods-manifest.json` define de forma deterministica os mods Forge compativeis com **Minecraft 26.3 / Forge 66.0.6**, exigindo unicidade de identificadores e preenchimento integral dos campos obrigatorios (`project_id`, `version_id`, `filename` e `sha256`).
- **Validacao Antecipada Antes de Rede ou Disco:** Toda alteracao no manifesto deve passar previamente pelo portao de schema e lint (`python app/scripts/operations/clean_workspace.py --area python --stage lint`) no **WSL Linux**, bloqueando entradas duplicadas ou malformadas antes de qualquer chamada externa.
- **Integridade Criptografica Inegociavel (SHA-256):** Todo artefato `.jar` baixado do Modrinth e armazenado pelo `LocalJarStore` em `app/runtime/mods/` deve ter seu checksum **SHA-256** validado contra o manifesto; qualquer divergencia acarreta descarte imediato do arquivo em disco e falha explicita da operacao.
- **Isolamento de Binarios no Controle de Versao:** Arquivos `*.jar` sincronizados em `app/runtime/mods/` existem exclusivamente em runtime local e permanecem estritamente bloqueados pelo `.gitignore`, versionando-se apenas `app/runtime/mods/mods-manifest.json`.
- **Segregacao Hexagonal e Telemetria Enxuta:** Validacoes de manifesto e checksum residem em `domain` e `application`, enquanto o adaptador Modrinth (`requests`) e o `LocalJarStore` residem em `infrastructure`, emitindo telemetria via `log_event` (~3 eventos `INFO` no caminho feliz, sem dump bruto da resposta Modrinth e com mascaramento de URLs).
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de validacao, CLI e auditoria executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em docstrings, documentacao e commits, **zero comentarios** no codigo-fonte e **zero emojis**.

---

## 2. Hard Gates da Sincronizacao de Mods (Inviolaveis)

Nenhuma alteracao em `app/runtime/mods/mods-manifest.json`, nos resolvers do Modrinth, no `LocalJarStore` ou no comando `sync-mods` pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Campos Obrigatorios e Compatibilidade** | `app/runtime/mods/mods-manifest.json` deve declarar compatibilidade com **Minecraft 26.3 / Forge 66.0.6** e conter, para cada mod, os campos `project_id`, `version_id`, `filename` e `sha256`. |
| **Unicidade de Identificadores** | Nenhum mod pode possuir identificador duplicado no array de `app/runtime/mods/mods-manifest.json`; duplicidades devem falhar na validacao de schema. |
| **Validacao de Schema Antes do Sync** | Executar `python app/scripts/operations/clean_workspace.py --area python --stage lint` no **WSL Linux** confirmando estrutura JSON, unicidade de IDs e campos obrigatorios. |
| **Integridade SHA-256 e Descarte Seguro** | Todo mod com hash informado deve ter seu **SHA-256** verificado apos o download; em caso de divergencia, o `LocalJarStore` deve descartar o arquivo e falhar com erro explicito. |
| **Nomenclatura Canonica em Disco** | Os binarios armazenados em `app/runtime/mods/*.jar` devem obedecer a convencao canonica `{mod_id}-{version}.jar`. |
| **Proibicao de Binarios `*.jar` no Git** | Nenhum arquivo `*.jar` pode ser adicionado ao staging ou commitado no Git (`git status` limpo de binarios de runtime, protegidos pelo `.gitignore`). |
| **Conformidade de Rede e Telemetria** | Resolucao via Modrinth utiliza `requests` com tratamento especifico (`requests.RequestException`, `json.JSONDecodeError`), mascaramento de URLs/tokens e proibicao de dump bruto em nivel `INFO`. |
| **Cobertura Branch 100% e Teto de 300 Linhas** | Alteracoes em resolvers, `LocalJarStore` ou CLI devem manter **100% de cobertura branch** (`make app-test`), tipagem `Mypy --strict` (`make app-validate`) e limite maximo de **300 linhas** por arquivo. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as quatro etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Edicao do Manifesto (`app/runtime/mods/mods-manifest.json`)
1. Abra o arquivo `app/runtime/mods/mods-manifest.json`.
2. Adicione ou atualize a entrada do mod assegurando a presenca e consistencia dos campos obrigatorios:
   - `project_id`
   - `version_id`
   - `filename`
   - `sha256`
3. Verifique que o identificador do mod e estritamente unico dentro do array e compativel com **Minecraft 26.3 / Forge 66.0.6**.

### Etapa 2: Validacao do Schema do Manifesto
1. Execute o portao de validacao JSON e lint Python no terminal **WSL Linux**:
   ```bash
   python app/scripts/operations/clean_workspace.py --area python --stage lint
   ```
2. Confirme que o validador aprova a estrutura JSON, a unicidade de identificadores e a presenca de todos os campos obrigatorios sem alertas.

### Etapa 3: Execucao da Sincronizacao via CLI (`python run.py sync-mods`)
1. Dispare o comando oficial de sincronizacao de mods no terminal **WSL Linux**:
   ```bash
   python run.py sync-mods
   ```
2. Acompanhe os eventos semanticos emitidos (`mods.sync.started`, `mods.sync.completed` e fechamento de ciclo), validando a resolucao na API Modrinth, o download dos arquivos `.jar` e a confirmacao de integridade criptografica via **SHA-256**.

### Etapa 4: Verificacao no Disco e Controle de Versao
1. Inspecione o diretorio `app/runtime/mods/` no **WSL Linux** para confirmar que os artefatos foram gravados com a nomenclatura canonica esperada:
   ```bash
   ls -la app/runtime/mods/
   ```
2. Verifique o estado da arvore Git para garantir que apenas `app/runtime/mods/mods-manifest.json` consta como alterado e nenhum binario `*.jar` foi adicionado ao stage:
   ```bash
   git status
   ```

### Matriz Consolidada de Componentes e Verificacao

| Componente / Superficie | Caminho Canonico | Responsabilidade | Evidencia de Validacao |
| :--- | :--- | :--- | :--- |
| **Manifesto de Mods** | `app/runtime/mods/mods-manifest.json` | Declara versao alvo (`26.3` / `66.0.6`) e lista unica de mods (`project_id`, `version_id`, `filename`, `sha256`). | `python app/scripts/operations/clean_workspace.py --area python --stage lint` |
| **Resolver Modrinth e `LocalJarStore`** | `app/src/infrastructure/adapters/` | Consulta metadados/artefatos na API Modrinth via `requests`, grava `{mod_id}-{version}.jar` e valida checksum **SHA-256**. | `make app-test` (**100% branch**) e `make app-validate` (`Mypy --strict`) |
| **Entrypoint CLI** | `run.py` e `app/src/presentation/cli/main.py` | Executa o fluxo `sync-mods` a partir do Composition Root com logging semantico enxuto. | `python run.py sync-mods` e `pytest app/tests/unit/presentation/test_cli.py` |
| **Armazenamento Local** | `app/runtime/mods/*.jar` | Persiste os binarios validados fora do controle de versao (`.gitignore`). | `ls -la app/runtime/mods/` e `git status` |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer alteracao ou execucao que apresente:

1. Entrada duplicada de mod ou omissao de `project_id`, `version_id`, `filename` ou `sha256` em `app/runtime/mods/mods-manifest.json`.
2. Execucao de `python run.py sync-mods` ou encerramento de edicao no manifesto sem aprovacao previa em `python app/scripts/operations/clean_workspace.py --area python --stage lint`.
3. Manutencao de arquivo `.jar` corrompido ou adulterado em `app/runtime/mods/` apos divergencia de **SHA-256**, ou bypass da checagem criptografica no `LocalJarStore`.
4. Presenca de arquivos `*.jar` rastreados ou em staging no `git status`, ou gravacao de binarios sob `app/src/`.
5. Dump da resposta JSON bruta da API Modrinth em nivel `INFO`, exposicao de URLs com parametros de query sem mascaramento, comentarios no codigo-fonte ou queda da cobertura branch abaixo de **100%**.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de alterar `app/runtime/mods/mods-manifest.json`, os resolvers do Modrinth ou o `LocalJarStore`, consulte `AGENTS.md`, `docs/configuration.md`, `.agents/rules/mcs-mod-sync.mdc`, `.agents/rules/mcs-runtime-data.mdc`, `.agents/rules/mcs-logging.mdc` e `.agents/rules/mcs-hexagonal.mdc`. Ao concluir no **WSL Linux**:

1. Execute `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e `make app-build`, confirmando **100% de cobertura branch**.
2. Execute `python app/scripts/operations/clean_workspace.py --stage clean` e verifique `ls -la app/runtime/mods/` e `git status` confirmando ausencia total de binarios `*.jar` no stage.
3. Sincronize `docs/configuration.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.