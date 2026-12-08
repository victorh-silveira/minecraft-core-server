---
name: mcs-infra-stack
description: >-
  Opera o ciclo de vida local do servidor Forge via Docker Compose, gerencia volumes
  em app/runtime, mantem o Dockerfile e alinha a infraestrutura local com o Kubernetes (AKS).
  Use when editing docker-compose.yml, Dockerfile, bind mounts, or running make docker-up.
---

# Habilidade: mcs-infra-stack — Minecraft Core Server

Habilidade operacional obrigatoria para operacao do ciclo de vida local do servidor Minecraft Forge (`26.3` / `66.0.6`), manutencao de `infra/docker/Dockerfile` e `infra/docker/docker-compose.yml`, gestao segura dos volumes persistentes em `app/runtime/` e sincronizacao de configuracoes com o cluster Kubernetes (Azure AKS) no repositorio **Minecraft Core Server**, em conformidade com `AGENTS.md`, `docs/infra-docker.md`, `docs/operations.md`, `.agents/rules/mcs-infra.mdc`, `.agents/rules/mcs-senior-docker.mdc` e `.agents/rules/mcs-runtime-data.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Fonte Unica da Verdade Local (`docker-compose.yml`):** O arquivo `infra/docker/docker-compose.yml` governa a execucao local do servidor Forge e deve espelhar com exatidao os diretorios persistentes de `app/runtime/` (`world`, `configs`, `mods`, `plugins`, `logs`, `database`).
- **Paridade Estrita com Kubernetes (`configmap.yaml`):** Toda variavel de ambiente ou parametro operacional introduzido ou alterado em `infra/docker/docker-compose.yml` deve ser refletido no ConfigMap correspondente em `infra/kubernetes/base/configmap.yaml`, evitando divergencia entre ambiente local e Azure AKS.
- **Seguranca e Determinismo de Contêineres:** `infra/docker/Dockerfile` adota multi-stage build, execucao `non-root`, tratamento de sinais `SIGTERM`/`SIGINT` no PID 1 e aprovacao continua via **Hadolint** e **Trivy**.
- **Protecao de Variaveis Locais (`.env`):** O arquivo `infra/docker/.env` e derivado localmente a partir de `infra/docker/.env.example` no **WSL Linux** e permanece bloqueado no controle de versao pelo `.gitignore`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos `make docker-*` e validadores rodam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** explicativos nos arquivos Docker/YAML e **zero emojis** em qualquer artefato.

---

## 2. Hard Gates da Stack Local e Paridade (Inviolaveis)

Nenhuma alteracao em `infra/docker/**`, bind mounts ou configuracoes de runtime pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Configuracao Local (`.env`)** | `infra/docker/.env` deve ser criado localmente a partir de `infra/docker/.env.example` (nunca commitado no Git), definindo explicitamente `FORGE_VERSION=66.0.6` e `SERVER_PORT=25565`. |
| **Ciclo de Vida e Disponibilidade** | O servidor Forge iniciado via `make docker-up` deve concluir a inicializacao em `make docker-logs` e aceitar conexoes na porta `25565`. |
| **Smoke Test Automatizado** | Toda alteracao na stack local deve passar no teste de fumaça automatizado via `make docker-smoke`. |
| **Conformidade Hadolint e Trivy** | `infra/docker/Dockerfile` deve passar sem erros em `hadolint infra/docker/Dockerfile` (`make app-lint`) e com zero misconfigurations bloqueantes no **Trivy** (`make app-security`). |
| **Isolamento de Volumes (`app/runtime/`)** | Bind mounts em `infra/docker/docker-compose.yml` devem isolar `app/runtime/` (`world`, `configs`, `mods`, `plugins`, `logs`, `database`) preservando `UID`/`GID` corretos e sem misturar dados com `app/src/`. |
| **Paridade com Kubernetes (`configmap.yaml`)** | Toda nova variavel de ambiente ou parametro adicionado a `infra/docker/docker-compose.yml` deve ser espelhado em `infra/kubernetes/base/configmap.yaml` e validado pelo **Kubeconform** (`make app-validate`). |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos (`#`) em `Dockerfile`, `docker-compose.yml` ou `configmap.yaml` (salvo diretivas formais de parser) e proibido o uso de emojis. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as quatro etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Configuracao de Variaveis
1. Garanta que `infra/docker/.env` exista localmente a partir do modelo versionado `infra/docker/.env.example`:
   ```bash
   cp infra/docker/.env.example infra/docker/.env
   ```
2. Confirme que as variaveis essenciais estao devidamente definidas em `infra/docker/.env`:
   - `FORGE_VERSION=66.0.6`
   - `SERVER_PORT=25565`

### Etapa 2: Inicializacao do Servidor Local
1. Inicie a stack local e acompanhe os logs de boot do servidor Forge no terminal **WSL Linux**:
   ```bash
   make docker-up
   make docker-logs
   ```
2. Verifique nos logs que o servidor Minecraft Forge concluiu o carregamento do mundo e dos mods e aguarda conexoes TCP na porta configurada (`25565`).

### Etapa 3: Validacao Estatica e Smoke Tests
1. Execute o smoke test automatizado do Docker Compose para validar saude e conectividade do contêiner:
   ```bash
   make docker-smoke
   ```
2. Valide a sintaxe, boas praticas e seguranca de `infra/docker/Dockerfile` com **Hadolint**:
   ```bash
   hadolint infra/docker/Dockerfile
   ```

### Etapa 4: Paridade com Kubernetes (`infra/kubernetes/base/configmap.yaml`)
1. Revise todas as variaveis de ambiente ou parametros adicionados ou alterados em `infra/docker/docker-compose.yml`.
2. Espelhe cada variavel ou parametro correspondente no manifesto `infra/kubernetes/base/configmap.yaml`, mantendo simetria entre execucao local e cluster Azure AKS.

### Matriz de Sincronizacao Local vs. Kubernetes

| Superficie Local (`infra/docker/`) | Superficie Kubernetes (`infra/kubernetes/`) | Requisito de Alinhamento |
| :--- | :--- | :--- |
| `infra/docker/.env` (derivado de `.env.example`) | Secrets / Workload Identity no Azure AKS | Parametros sensiveis externalizados fora do Git; `FORGE_VERSION=66.0.6` e `SERVER_PORT=25565` consistentes. |
| `infra/docker/docker-compose.yml` (variaveis de ambiente) | `infra/kubernetes/base/configmap.yaml` | Todo parametro nao sensivel adicionado ao Compose deve existir com semantica equivalente no `configmap.yaml`. |
| Bind mounts em `app/runtime/` (`world`, `configs`, `mods`, `plugins`, `logs`, `database`) | `PersistentVolumeClaim` no `StatefulSet` (`overlays/prod/`) | Mesma estrutura de diretorios persistentes e permissoes de escrita compatíveis com o usuario `non-root`. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer alteracao ou operacao que apresente:

1. Commit do arquivo `infra/docker/.env` no controle de versao ou divergencia nas chaves `FORGE_VERSION=66.0.6` e `SERVER_PORT=25565`.
2. Encerramento de alteracao em `infra/docker/` sem execucao aprovada de `make docker-smoke` e `hadolint infra/docker/Dockerfile`.
3. Adicao de variavel de ambiente ou parametro operacional em `infra/docker/docker-compose.yml` sem o espelhamento correspondente em `infra/kubernetes/base/configmap.yaml`.
4. Bind mounts apontando para `app/src/`, divergencia de `UID`/`GID` impedindo escrita em `app/runtime/` ou perda de sinais `SIGTERM`/`SIGINT` no PID 1.
5. Comentarios explicativos (`#`) em `Dockerfile`, `docker-compose.yml` ou `configmap.yaml`, ou uso de emojis.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de alterar `infra/docker/Dockerfile`, `infra/docker/docker-compose.yml`, bind mounts ou variaveis de runtime, consulte `AGENTS.md`, `docs/infra-docker.md`, `docs/operations.md`, `.agents/rules/mcs-infra.mdc` e `.agents/rules/mcs-senior-docker.mdc`. Ao concluir no **WSL Linux**:

1. Execute `make app-lint` (inclui **Hadolint**), `make app-validate` (inclui **Kubeconform** validando `infra/kubernetes/base/configmap.yaml`) e `make app-security` (inclui **Trivy**).
2. Execute `python app/scripts/operations/clean_workspace.py --stage clean` e confirme via `git status` que `infra/docker/.env` e dados de `app/runtime/` nao estao rastreados.
3. Sincronize `docs/infra-docker.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.