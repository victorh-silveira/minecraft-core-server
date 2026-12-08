---
name: mcs-python-deps
description: >-
  Adiciona, atualiza e sincroniza dependencias Python do projeto em pyproject.toml e requirements.
  Audita vulnerabilidades com pip-audit e garante integridade do ambiente virtual WSL.
  Use when modifying requirements, installing Python libraries, or running pip-audit.
---

# Habilidade: mcs-python-deps — Minecraft Core Server

Habilidade operacional obrigatoria para adicao, atualizacao, remocao e auditoria de dependencias Python no repositorio **Minecraft Core Server**. Governa o espelhamento declarativo entre `app/pyproject.toml` e os arquivos `app/requirements*.txt`, a sincronizacao deterministica do ambiente virtual `.venv` via `ensure-dev-env.sh` no **WSL Linux** e a verificacao de vulnerabilidades (CVEs) com `pip-audit`, em conformidade com `AGENTS.md`, `docs/engineering-python-deps.md`, `.agents/rules/mcs-python-deps.mdc`, `.agents/rules/mcs-hexagonal.mdc` e `.agents/rules/mcs-senior-posture.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Triplo Alinhamento Declarativo:** Toda especificacao de pacote em `app/pyproject.toml` deve ser espelhada com exatidao em `app/requirements.txt` (producao) ou `app/requirements-dev.txt` (desenvolvimento), eliminando qualquer divergencia entre manifestos.
- **Minimalismo e Soberania da Biblioteca Padrao:** Nenhuma biblioteca externa pode ser introduzida para resolver funcoes suportadas nativamente pela `stdlib` do Python (`pathlib`, `json`, `dataclasses`, `urllib`, `hashlib`, `typing`).
- **Compatibilidade com Python 3.13+ e Arquitetura Hexagonal:** Todas as restricoes de versao devem ser semanticamente compativeis com **Python 3.13+**, e pacotes de producao aprovados permanecem confinados exclusivamente a camada `app/src/infrastructure/`.
- **Sincronizacao Deterministica do `.venv` (`ensure-dev-env.sh`):** A instalacao no ambiente virtual local `.venv` e acionada via `make app-install` no **WSL Linux**, onde o script `ensure-dev-env.sh` detecta alteracoes pelo hash **SHA-256** dos manifestos e atualiza os pacotes de forma reproduzivel.
- **Seguranca Continua (Zero CVEs):** Nenhuma alteracao de dependencias pode ser integrada sem aprovacao limpa do `pip-audit` (`"No known vulnerabilities found"`) sob `make app-security`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de instalacao, auditoria e validacao executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** nos arquivos de manifesto e **zero emojis**.

---

## 2. Hard Gates de Dependencias Python e Ambiente WSL (Inviolaveis)

Nenhuma alteracao em `app/pyproject.toml`, `app/requirements.txt` ou `app/requirements-dev.txt` pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Espelhamento de Producao** | Todo pacote adicionado em `app/pyproject.toml` sob `[project.dependencies]` deve constar com exatamente a mesma especificacao em `app/requirements.txt`. |
| **Espelhamento de Desenvolvimento** | Todo pacote adicionado em `app/pyproject.toml` sob `[project.optional-dependencies.dev]` deve constar com exatamente a mesma especificacao em `app/requirements-dev.txt`. |
| **Compatibilidade Python 3.13+** | Toda especificacao de versao deve declarar restricao semantica compativel com **Python 3.13+**. |
| **Minimalismo Frente a `stdlib`** | Proibido adicionar bibliotecas externas para funcionalidades nativas de `pathlib`, `json`, `dataclasses`, `urllib` ou equivalentes da biblioteca padrao Python. |
| **Sincronizacao via `make app-install`** | Executar `make app-install` no **WSL Linux**, confirmando que o script `ensure-dev-env.sh` detectou a alteracao pelo hash **SHA-256** e instalou os pacotes no `.venv`. |
| **Auditoria `pip-audit` Limpa** | Executar `make app-security` no **WSL Linux** e confirmar que o `pip-audit` retorna `"No known vulnerabilities found"`; diante de CVE ativa, selecionar obrigatoriamente uma versao corrigida. |
| **Zero Codigo Morto (`Vulture`) e Cobertura 100%** | Pacotes removidos do codigo devem ser expurgados dos manifestos; manter aprovacao em `make app-lint`, `make app-validate` (`Mypy --strict`) e **100% de cobertura branch** em `make app-test`. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos (`#`) em `pyproject.toml` ou `requirements*.txt` e proibido o uso de emojis. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as tres etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Edicao Declarativa
1. Avalie previamente se a necessidade ja e atendida nativamente pela biblioteca padrao do Python (`pathlib`, `json`, `dataclasses`, `urllib`) e verifique compatibilidade com **Python 3.13+**.
2. Abra `app/pyproject.toml` e adicione ou atualize o pacote na secao correspondente:
   - `[project.dependencies]` para dependencias de producao (runtime).
   - `[project.optional-dependencies.dev]` para dependencias de desenvolvimento e qualidade.
3. Espelhe exatamente a mesma especificacao de pacote e restricao de versao em `app/requirements.txt` (producao) ou `app/requirements-dev.txt` (desenvolvimento), sem comentarios explicativos.

### Etapa 2: Reinstalacao e Sincronizacao do Ambiente (`.venv`)
1. No terminal **WSL Linux**, execute o alvo oficial de instalacao:
   ```bash
   make app-install
   ```
2. Confirme a execucao do script `ensure-dev-env.sh`, que detecta a modificacao nos manifestos por meio do calculo de hash **SHA-256** e instala os novos pacotes de forma deterministica dentro do ambiente virtual `.venv`.

### Etapa 3: Auditoria de Seguranca (`pip-audit`)
1. Execute o scanner de vulnerabilidades e portoes de seguranca no terminal **WSL Linux**:
   ```bash
   make app-security
   ```
2. Verifique na saida da execucao que o `pip-audit` retorna exatamente `"No known vulnerabilities found"`.
3. Caso alguma vulnerabilidade (CVE) seja reportada, identifique e fixe uma versao corrigida nos manifestos (`app/pyproject.toml` e `app/requirements*.txt`), repetindo `make app-install` e `make app-security` ate obter conformidade integral.

### Matriz Consolidada de Arquivos e Sincronizacao

| Escopo do Pacote | Secao em `app/pyproject.toml` | Arquivo Espelho | Mecanismo de Validacao |
| :--- | :--- | :--- | :--- |
| **Producao (Runtime)** | `[project.dependencies]` | `app/requirements.txt` | Hash **SHA-256** em `ensure-dev-env.sh` (`make app-install`) + `pip-audit` (`make app-security`). |
| **Desenvolvimento (QA)** | `[project.optional-dependencies.dev]` | `app/requirements-dev.txt` | Hash **SHA-256** em `ensure-dev-env.sh` (`make app-install`) + `pip-audit` (`make app-security`). |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer alteracao de dependencias que apresente:

1. Divergencia de nome ou restricao de versao entre `app/pyproject.toml` e `app/requirements.txt` / `app/requirements-dev.txt`.
2. Instalacao manual via `pip install` avulso sem atualizar os manifestos declarativos e sincronizar via `make app-install` (`ensure-dev-env.sh`).
3. Encerramento de alteracao sem verificacao limpa de `make app-security` (`"No known vulnerabilities found"` no `pip-audit`) ou tentativa de ignorar CVEs reportadas.
4. Adicao de pacotes externos redundantes para tarefas cobertas por `pathlib`, `json`, `dataclasses` ou `urllib`, ou importacao de bibliotecas externas em `app/src/domain/` ou `app/src/application/`.
5. Presenca de comentarios explicativos (`#`) nos arquivos de dependencias, dependencias orfas apontadas pelo `Vulture` ou emojis.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de modificar `app/pyproject.toml`, `app/requirements.txt` ou `app/requirements-dev.txt`, consulte `AGENTS.md`, `docs/engineering-python-deps.md`, `.agents/rules/mcs-python-deps.mdc` e `.agents/rules/mcs-hexagonal.mdc`. Ao concluir no **WSL Linux**:

1. Execute `make app-install` (confirmando sincronizacao do `.venv` via hash **SHA-256** em `ensure-dev-env.sh`) e `make app-security` (confirmando `"No known vulnerabilities found"` no `pip-audit`).
2. Execute `make app-lint`, `make app-validate`, `make app-test` e `make app-build`, garantindo **100% de cobertura branch** e ausencia de pacotes ociosos.
3. Execute `python app/scripts/operations/clean_workspace.py --stage clean`, verifique `git status`, sincronize `docs/engineering-python-deps.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** (`deps`) validado por `linters/commitlint.config.mjs`.