---
name: mcs-repo-hygiene
description: >-
  Audita e remove codigo morto, variaveis nao utilizadas, dependencias orfas e arquivos
  temporarios com base em evidencias estaticas. Use when cleaning unused code, removing
  obsolete modules, or addressing Vulture and dead code findings.
---

# Habilidade: mcs-repo-hygiene — Minecraft Core Server

Habilidade operacional obrigatoria para auditoria, saneamento e remocao segura de codigo morto, variaveis sem uso, dependencias orfas e residuos temporarios no repositorio **Minecraft Core Server**. Governa a deteccao estatica via **Vulture** (`vulture app/src app/scripts/operations run.py`), a verificacao global de referencias dinamicas com `git grep`, a exclusao segura respaldada por testes (`make app-test`) e o expurgo deterministico de caches locais via `clean_workspace.py`, em conformidade com `AGENTS.md`, `docs/engineering-repo-hygiene.md`, `.agents/rules/mcs-repo-hygiene.mdc`, `.agents/rules/mcs-python-deps.mdc` e `.agents/rules/mcs-surface-sync.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Saneamento Baseado em Evidencias Estaticas:** Toda remocao de funcoes, classes, metodos, variaveis ou modulos apoia-se na analise estatica do **Vulture** sobre `app/src`, `app/scripts/operations` e `run.py`, avaliando prioritariamente achados com confianca acima de **70%**.
- **Verificacao Previa de Referencias Dinamicas (`git grep`):** Nenhum simbolo apontado como ocioso pode ser excluido sem confirmacao global via `git grep`, evitando falsos positivos em pontos de entrada CLI, chamadas dinamicas, protocolos ou suites de teste.
- **Exclusao Cirurgica e Sem Regressao:** Codigo morto e removido diretamente do controle de versao (proibindo blocos comentados), seguido da execucao imediata de `make app-test` para assegurar estabilidade funcional e **100% de cobertura branch**.
- **Expurgo Deterministico de Artefatos Efemeros:** Diretorios de cache e residuos temporarios (`_tmp*`, `.coverage`, `*.pyc`, `__pycache__`, `.pytest_cache`) sao removidos exclusivamente pelo estagio `clean` do orquestrador (`python app/scripts/operations/clean_workspace.py --stage clean`), preservando intactos os arquivos `.gitkeep` versionados em `app/runtime/`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de auditoria, busca e limpeza executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** no codigo-fonte e **zero emojis**.

---

## 2. Hard Gates de Higiene e Codigo Morto (Inviolaveis)

Nenhuma operacao de limpeza ou saneamento de codigo pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Inspecao Estatica (`Vulture` > 70%)** | Executar `vulture app/src app/scripts/operations run.py` no **WSL Linux** e tratar todos os achados validos com confianca acima de **70%**, mantendo `make app-lint` limpo. |
| **Confirmacao Global (`git grep`)** | Antes de excluir qualquer funcao, classe, metodo ou variavel, executar `git grep "<nome_do_simbolo>"` confirmando ausencia de referencias dinamicas ou indiretas. |
| **Exclusao Definitiva (Sem Codigo Comentado)** | Remover o codigo morto por completo do arquivo; proibido manter funcoes, imports ou trechos obsoletos comentados no repositorio. |
| **Validacao Contra Regressao (`make app-test`)** | Executar `make app-test` apos a remocao do codigo morto, comprovando ausencia de regressoes e manutencao de **100% de cobertura branch**. |
| **Expurgo de Caches via Orquestrador** | Executar `python app/scripts/operations/clean_workspace.py --stage clean` para eliminar `_tmp*`, `.coverage`, `*.pyc`, `__pycache__` e `.pytest_cache`. |
| **Preservacao de `.gitkeep` em `app/runtime/`** | Garantir que os marcadores `.gitkeep` versionados em `app/runtime/{world,configs,mods,plugins,logs,database}` permaneçam intactos apos a limpeza. |
| **Auditoria de Dependencias Orfas e `git status`** | Remover pacotes nao utilizados de `app/pyproject.toml` e `app/requirements*.txt` e encerrar com `git status` livre de arquivos `untracked` indesejados. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as quatro etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Inspecao com Vulture
1. Execute o analisador estatico de codigo morto no terminal **WSL Linux** cobrindo todas as superficies Python de producao e operacoes:
   ```bash
   vulture app/src app/scripts/operations run.py
   ```
2. Analise os apontamentos emitidos, priorizando e avaliando cada achado com nivel de confianca acima de **70%**.

### Etapa 2: Confirmacao de Referencias Dinamicas (`git grep`)
1. Para cada funcao, classe, metodo, atributo ou constante candidata a remocao, execute uma busca global no repositorio antes de editar o arquivo:
   ```bash
   git grep "nome_do_simbolo"
   ```
2. Confirme que o simbolo nao e invocado dinamicamente (por exemplo, via despacho de CLI, reflexao, mapeamentos declarativos ou suites em `app/tests/`). Caso exista dependencia orfa associada em `app/pyproject.toml` ou `app/requirements*.txt`, planeje sua remocao conjunta conforme `.agents/skills/mcs-python-deps`.

### Etapa 3: Exclusao Segura e Validacao de Testes
1. Remova definitivamente o codigo morto e eventuais imports ou fixtures obsoletos, sem deixar comentarios residuais e mantendo cada arquivo abaixo de **300 linhas**.
2. Execute a suite completa de testes no **WSL Linux** para confirmar que nao houve regressao e que a cobertura **branch** permanece em **100%**:
   ```bash
   make app-test
   ```

### Etapa 4: Limpeza de Caches Locais (`clean_workspace.py`)
1. Acione o estagio `clean` do orquestrador oficial para eliminar diretorios e arquivos temporarios locais (`_tmp*`, `.coverage`, `*.pyc`, `__pycache__`, `.pytest_cache`):
   ```bash
   python app/scripts/operations/clean_workspace.py --stage clean
   ```
2. Verifique com `git status` que nenhum residuo temporario permaneceu no disco e que os arquivos `.gitkeep` em `app/runtime/` foram preservados.

### Matriz Consolidada de Auditoria e Limpeza

| Etapa | Comando Canonico (WSL Linux) | Alvo / Escopo | Criterio de Aceitacao |
| :--- | :--- | :--- | :--- |
| **1. Deteccao Estatica** | `vulture app/src app/scripts/operations run.py` | Codigo-fonte, orquestradores e CLI | Achados com confianca acima de **70%** identificados e triados. |
| **2. Rastreio Global** | `git grep "nome_do_simbolo"` | Todo o repositorio rastreado | Ausencia comprovada de uso dinamico ou indireto antes da exclusao. |
| **3. Validacao Funcional** | `make app-test` | Suite unitaria e de integracao | Zero regressoes e **100% de cobertura branch** nas quatro camadas. |
| **4. Expurgo de Caches** | `python app/scripts/operations/clean_workspace.py --stage clean` | Workspace local (`_tmp*`, `.coverage`, `__pycache__`, `.pytest_cache`) | Workspace limpo com `.gitkeep` preservados em `app/runtime/`. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer acao de limpeza ou alteracao que apresente:

1. Exclusao de funcao, classe ou simbolo sem confirmacao previa via `git grep "nome_do_simbolo"`, quebrando chamadas dinamicas ou contratos de protocolo.
2. Comentario de blocos de codigo obsoleto em vez de sua remocao definitiva do repositorio.
3. Criacao de whitelists artificiais ou supressoes para calar o **Vulture** em achados legitimos acima de **70%** de confianca.
4. Encerramento de limpeza sem execucao de `make app-test` ou com queda da cobertura branch abaixo de **100%**.
5. Remocao acidental de arquivos `.gitkeep` em `app/runtime/` ou encerramento da tarefa sem executar `python app/scripts/operations/clean_workspace.py --stage clean`.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de remover modulos, simbolos ou dependencias orfas, consulte `AGENTS.md`, `docs/engineering-repo-hygiene.md`, `.agents/rules/mcs-repo-hygiene.mdc` e `.agents/rules/mcs-python-deps.mdc`. Ao concluir no **WSL Linux**:

1. Execute `vulture app/src app/scripts/operations run.py` e `make app-lint` confirmando zero alertas de codigo morto.
2. Execute `make app-validate` (`Mypy --strict`), `make app-security` e `make app-test` (**100% de cobertura branch**).
3. Execute `python app/scripts/operations/clean_workspace.py --stage clean`, verifique `git status`, sincronize `docs/` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.