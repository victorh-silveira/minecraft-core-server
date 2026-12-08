---
name: mcs-ops-runbook
description: >-
  Runbook de operacoes do servidor Minecraft Forge em producao (AKS) e local (Docker).
  Cobre backup e restauracao de mundo, comandos via RCON, gestao de annotations de rede
  e troubleshooting. Use when managing Kubernetes deployments, backups, or server maintenance.
---

# Habilidade: mcs-ops-runbook — Minecraft Core Server

Habilidade operacional obrigatoria para sustentacao, manutencao, backup, restauracao, administracao via RCON, gestao de annotations de rede e diagnostico de incidentes do servidor Minecraft Forge (**Minecraft 26.3 / Forge 66.0.6**) tanto em producao no **Azure AKS** quanto no ambiente local **Docker Compose**, em conformidade com `AGENTS.md`, `docs/operations.md`, `docs/azure.md`, `docs/infra-docker.md`, `.agents/rules/mcs-senior-cloud.mdc`, `.agents/rules/mcs-infra.mdc` e `.agents/rules/mcs-runtime-data.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Consistencia Transacional em Backups e Restauracoes:** Nenhum snapshot ou copia de volume de mundo pode ser realizado com escrita ativa em disco; o fluxo exige pausa controlada via RCON (`save-off` e `save-all flush`), execucao do snapshot e reativacao imediata do salvamento (`save-on`).
- **Administracao Segura via `rcon-cli`:** Comandos administrativos no servidor Forge sao executados via `rcon-cli` diretamente no contêiner `minecraft` sem expor console interativo bruto nem registrar senhas RCON em texto claro.
- **Declaratividade em Annotations e Rede:** Toda alteracao de annotations de rede, IP publico ou parametros do LoadBalancer (`mc-server-game`) deve ser refletida nos manifestos Kustomize em `infra/kubernetes/` para evitar drift de configuracao no cluster AKS.
- **Diagnostico Baseado em Evidencias:** Antes de reiniciar pods ou recriar volumes diante de `CrashLoopBackOff` ou falha de probe, inspecione os logs do contêiner Forge (`--tail=200`) para identificar conflitos de memoria JVM, timeouts de startup probe ou incompatibilidade de mods.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos `az`, `kubectl`, `docker` e `make` executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** nos blocos de comandos/manifestos e **zero emojis**.

---

## 2. Hard Gates de Operacoes e Contingencia (Inviolaveis)

Nenhuma intervencao operacional ou atualizacao de runbook pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Consistencia Atomica de Backup** | Antes de criar snapshot do volume persistente, executar obrigatoriamente `rcon-cli "save-off"` seguido de `rcon-cli "save-all flush"`, garantindo reativacao com `rcon-cli "save-on"` imediatamente apos a captura. |
| **Seguranca na Restauracao de Mundo** | Operacoes de restore de `world/` exigem interrupcao controlada do processo do servidor (escala para zero no `StatefulSet` `mc-server` ou `make docker-down`) antes da substituicao dos arquivos, evitando corrupcao de chunks. |
| **Execucao Controlada via `rcon-cli`** | Comandos administrativos devem usar `rcon-cli` dentro do contêiner `minecraft` (`mc-server-0` no AKS ou servico Forge no Compose), sem expor senhas RCON em historico ou logs. |
| **Governanca de Annotations de Rede** | Qualquer ajuste em annotations de rede ou LoadBalancer do servico `mc-server-game` deve ser sincronizado em `infra/kubernetes/` e validado via **Kubeconform** (`make app-validate`). |
| **Diagnostico Previo em `CrashLoopBackOff`** | Diante de falha de boot, coletar `kubectl logs mc-server-0 -n minecraft-server-prod -c minecraft --tail=200` (ou `make docker-logs`) antes de qualquer acao corretiva. |
| **Autenticacao Federada (Zero Segredos Estaticos)** | O acesso operacional ao cluster `aks-minecraft-server-prod` utiliza credenciais federadas (OIDC / Entra ID), proibindo chaves estaticas gravadas no repositorio. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos nos blocos de comando/YAML e proibido o uso de emojis em relatorios operacionais ou commits. |

---

## 3. Procedimentos Operacionais Passo a Passo

Execute obrigatoriamente as rotinas abaixo no terminal **WSL Linux**:

### Etapa 1: Inspecao de Saude e Status no Cluster AKS
1. Obtenha as credenciais do cluster produtivo no **WSL Linux** e verifique o estado dos pods do `StatefulSet`:
   ```bash
   az aks get-credentials -g rg-minecraft-server-prod -n aks-minecraft-server-prod
   kubectl get pods -n minecraft-server-prod -l app.kubernetes.io/name=minecraft-server
   ```
2. Consulte o servico LoadBalancer para confirmar o endereco IP publico e o mapeamento da porta TCP `25565`:
   ```bash
   kubectl get svc mc-server-game -n minecraft-server-prod
   ```
3. Para inspecao equivalente no ambiente local Docker, utilize `make docker-ps` e `make docker-smoke`.

### Etapa 2: Execucao de Comandos Administrativos via RCON
1. Envie comandos administrativos ao servidor Forge no AKS por meio do utilitario `rcon-cli` no contêiner `minecraft`:
   ```bash
   kubectl exec -it mc-server-0 -n minecraft-server-prod -c minecraft -- rcon-cli "op AnonymousNoobz"
   kubectl exec -it mc-server-0 -n minecraft-server-prod -c minecraft -- rcon-cli "whitelist list"
   ```
2. No ambiente local Docker, execute `rcon-cli` sobre o servico do servidor definido em `infra/docker/docker-compose.yml` sem expor credenciais RCON na linha de comando.

### Etapa 3: Backup Consistente e Restauracao do Mundo
1. Pause temporariamente a escrita em disco e force a gravacao integral dos chunks pendentes via RCON:
   ```bash
   kubectl exec -i mc-server-0 -n minecraft-server-prod -c minecraft -- rcon-cli "save-off"
   kubectl exec -i mc-server-0 -n minecraft-server-prod -c minecraft -- rcon-cli "save-all flush"
   ```
2. Execute o snapshot do volume persistente de dados (`PersistentVolumeClaim` em producao ou copia consistente de `app/runtime/world/` em ambiente local).
3. Reative imediatamente o salvamento automatico do servidor apos a conclusao do snapshot:
   ```bash
   kubectl exec -i mc-server-0 -n minecraft-server-prod -c minecraft -- rcon-cli "save-on"
   ```
4. Em caso de restauracao de backup, interrompa o servidor antes de sobrescrever o diretorio `world/`, valide as permissoes de `UID`/`GID` do volume e reinicie o pod/contêiner acompanhando os logs de integridade.

### Etapa 4: Gestao de Annotations de Rede e Troubleshooting de Inicializacao
1. Em caso de falha de boot (`CrashLoopBackOff`), falha de probes (`startupProbe`, `livenessProbe`, `readinessProbe`) ou indisponibilidade na porta `25565`, inspecione os ultimos logs do contêiner Forge:
   ```bash
   kubectl logs mc-server-0 -n minecraft-server-prod -c minecraft --tail=200
   ```
2. Analise nos logs:
   - Esgotamento de memoria heap da JVM (`OutOfMemoryError` ou encerramento por OOMKilled do Kubernetes).
   - Incompatibilidade de versao de mods ou loader frente a **Minecraft 26.3 / Forge 66.0.6**.
   - Tempos de inicializacao excedendo o limite configurado na `startupProbe`.
3. Caso seja necessario ajustar annotations de rede ou LoadBalancer do servico `mc-server-game`, aplique a alteracao nos manifestos Kustomize em `infra/kubernetes/` e valide com **Kubeconform** (`make app-validate`) antes de sincronizar o cluster.

### Matriz de Referencia Rapida de Ambientes

| Recurso / Operacao | Producao (Azure AKS) | Local (Docker Compose) |
| :--- | :--- | :--- |
| **Identificador do Ambiente** | Resource Group `rg-minecraft-server-prod` / Cluster `aks-minecraft-server-prod` | `infra/docker/docker-compose.yml` no **WSL Linux** |
| **Namespace / Instancia** | Namespace `minecraft-server-prod` / Pod `mc-server-0` (`-c minecraft`) | Servico Forge configurado em `infra/docker/docker-compose.yml` |
| **Exposicao de Rede** | Service LoadBalancer `mc-server-game` (porta TCP `25565`) | Porta mapeada `SERVER_PORT=25565` no host local |
| **Persistencia de Mundo** | `PersistentVolumeClaim` com `storageClass` de disco gerenciado | Bind mount em `app/runtime/world/` |
| **Inspecao de Logs** | `kubectl logs mc-server-0 -n minecraft-server-prod -c minecraft --tail=200` | `make docker-logs` |

---

## 4. Anti-Padroes Bloqueados em Operacao

Rejeite imediatamente qualquer procedimento ou alteracao que apresente:

1. Criacao de snapshot ou copia de backup do mundo sem execucao previa de `rcon-cli "save-off"` e `rcon-cli "save-all flush"`, ou esquecimento de reativar com `rcon-cli "save-on"`.
2. Restauracao de arquivos em `world/` enquanto o processo do servidor Forge ainda estiver em execucao e escrevendo em disco.
3. Alteracao manual de annotations de rede ou configuracoes do servico `mc-server-game` diretamente no cluster sem atualizacao correspondente em `infra/kubernetes/`.
4. Exposicao de senhas RCON, tokens ou segredos em texto claro nos comandos, manifestos YAML ou relatorios de incidente.
5. Reinicio cego de pods em `CrashLoopBackOff` sem inspecao previa via `kubectl logs mc-server-0 -n minecraft-server-prod -c minecraft --tail=200`.

---

## 5. Fontes Canonicas e Protocolo de Encerramento Operacional

Antes de executar rotinas de manutencao ou alterar manifestos operacionais, consulte `AGENTS.md`, `docs/operations.md`, `docs/azure.md`, `docs/infra-docker.md`, `.agents/rules/mcs-senior-cloud.mdc` e `.agents/rules/mcs-infra.mdc`. Ao concluir qualquer alteracao de arquivos de infraestrutura ou runbook no **WSL Linux**:

1. Execute `make app-lint`, `make app-validate` (incluindo **Kubeconform**) e `make app-security`.
2. Execute `python app/scripts/operations/clean_workspace.py --stage clean` e verifique `git status` confirmando ausencia de dados de `app/runtime/` ou segredos locais.
3. Sincronize `docs/operations.md`, `docs/azure.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.