---
name: mcs-senior-cloud-ops
description: >-
  Aplica as diretrizes de Cloud Ops e DevOps senior em contêineres, Kustomize, Terraform
  e Azure AKS. Assegura identidade federada (OIDC), politicas de probes e seguranca Trivy.
  Use when deploying to AKS, managing Azure Terraform modules, or updating GitHub Actions.
---

# Habilidade: mcs-senior-cloud-ops — Minecraft Core Server

Habilidade operacional obrigatoria para engenharia de nuvem, infraestrutura como codigo (Terraform), orquestracao Kubernetes/Kustomize, seguranca de contêineres e operacao produtiva no **Azure AKS** e **GitHub Actions** no repositorio **Minecraft Core Server**, em conformidade com `AGENTS.md`, `docs/azure.md`, `docs/operations.md`, `docs/infra-docker.md`, `.agents/rules/mcs-senior-cloud.mdc`, `.agents/rules/mcs-infra.mdc`, `.agents/rules/mcs-senior-docker.mdc` e `.agents/rules/mcs-cicd.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Identidade Federada e Zero Segredos Estaticos (OIDC):** Toda interacao de CI/CD no GitHub Actions ou autenticacao de workloads no Azure AKS utiliza exclusivamente **Azure Workload Identity** baseada em federacao OIDC, banindo `ARM_CLIENT_SECRET`, tokens fixos ou credenciais estaticas em arquivos `.tf`, `.tfvars`, YAML ou workflows.
- **Modularidade e Testabilidade Terraform:** Componentes de infraestrutura em `infra/terraform/modules/` permanecem estritamente modulares, desacoplados do estado produtivo (`infra/terraform/live/prod/`), formatados (`terraform fmt -check`), inspecionados via `linters/.tflint.hcl` e validados com suites nativas `terraform test`.
- **Renderizacao e Validacao Estrita Kustomize/Kubeconform:** Os manifestos organizados em `infra/kubernetes/base/` e `infra/kubernetes/overlays/prod/` devem compilar de forma deterministica via `kustomize build` e passar na validacao estrita de schema do `kubeconform -strict -summary`, preservando probes de `startup`, `liveness` e `readiness` e `StatefulSet` com disco gerenciado no AKS Free tier.
- **Seguranca Continua por Padrao (Trivy e Tfsec):** Nenhuma alteracao em Dockerfiles, manifestos Kubernetes ou codigo Terraform pode introduzir misconfigurations de severidade **alta (HIGH)** ou **critica (CRITICAL)** nas auditorias `trivy config` e `tfsec`.
- **Paridade Local e Esteira CI/CD:** Os comandos executados localmente no **WSL Linux** espelham fielmente os jobs do GitHub Actions (com cache de `~/.cache/pip`, `~/.tflint.d/plugins` e Actionlint, alem de `[skip-cd]` consciente em commits puramente documentais ou de metadados).
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de validacao, renderizacao e auditoria executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em documentacao e commits, **zero comentarios** em arquivos HCL/YAML/Docker e **zero emojis**.

---

## 2. Hard Gates de Cloud Ops, IaC e Seguranca (Inviolaveis)

Nenhuma alteracao em `infra/terraform/**`, `infra/kubernetes/**`, `infra/docker/**` ou `.github/**` pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Formatacao e Linter Terraform (`TFLint`)** | Executar `terraform fmt -check infra/terraform/`, `tflint --init --config=linters/.tflint.hcl` e `tflint --config=linters/.tflint.hcl infra/terraform/live/prod` sem erros. |
| **Smoke Test de Modulo (`terraform test`)** | Modulos em `infra/terraform/modules/` (incluindo `infra/terraform/modules/label`) devem permanecer desacoplados do estado produtivo e passar em `terraform test`. |
| **Renderizacao Kustomize e Kubeconform** | `kustomize build infra/kubernetes/overlays/prod | kubeconform -strict -summary` deve executar sem erros de sintaxe ou schema. |
| **Probes e Persistencia no Azure AKS** | Cluster AKS operando no **Free tier** com `StatefulSet`, `PersistentVolumeClaim` em disco gerenciado e probes de `startup`, `liveness` e `readiness` na porta TCP `25565` ou RCON. |
| **Auditoria Trivy e Tfsec (Zero High/Critical)** | Executar `trivy config infra/docker`, `trivy config infra/kubernetes` e `tfsec infra/terraform` confirmando **zero misconfigurations** de severidade alta ou critica. |
| **Autenticacao Federada OIDC** | Proibido usar `ARM_CLIENT_SECRET` ou credenciais estaticas em workflows `.github/` ou arquivos IaC; exigir federacao OIDC / Azure Workload Identity. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos (`#`, `//`, `/* */`) nos arquivos `.tf`, `.yaml` ou `Dockerfile` e proibido o uso de emojis. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as tres etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Modificacao e Validacao de Modulos Terraform
1. Crie ou altere modulos reutilizaveis em `infra/terraform/modules/` mantendo isolamento completo em relacao ao estado concreto de `infra/terraform/live/prod/`.
2. Formate o codigo HCL, inicialize os plugins e valide a configuracao com `linters/.tflint.hcl` no **WSL Linux**:
   ```bash
   terraform fmt -check infra/terraform/
   tflint --init --config=linters/.tflint.hcl
   tflint --config=linters/.tflint.hcl infra/terraform/live/prod
   ```
3. Execute o smoke test nativo do Terraform sobre o modulo correspondente:
   ```bash
   cd infra/terraform/modules/label && terraform test
   ```

### Etapa 2: Validacao de Manifestos Kubernetes e Kustomize
1. Aplique as alteracoes necessarias nos recursos base em `infra/kubernetes/base/` ou nas customizacoes produtivas em `infra/kubernetes/overlays/prod/`, garantindo alinhamento com `infra/docker/docker-compose.yml` e probes de saude na porta `25565` ou RCON.
2. Renderize o overlay de producao e valide estritamente todos os schemas Kubernetes com **Kubeconform** no **WSL Linux**:
   ```bash
   kustomize build infra/kubernetes/overlays/prod | kubeconform -strict -summary
   ```

### Etapa 3: Auditoria de Seguranca de Infraestrutura (Trivy e Tfsec)
1. Execute a suite completa de seguranca cloud sobre contêineres, manifestos Kubernetes e codigo Terraform no **WSL Linux**:
   ```bash
   trivy config infra/docker
   trivy config infra/kubernetes
   tfsec infra/terraform
   ```
2. Confirme nas saidas que **zero misconfigurations de severidade alta ou critica** foram introduzidas, corrigindo qualquer achado na causa raiz antes de prosseguir.

### Matriz Consolidada de Validacao Cloud Ops

| Superficie | Comandos Canonicos (WSL Linux) | Criterio de Aprovacao |
| :--- | :--- | :--- |
| **Terraform (`infra/terraform/`)** | `terraform fmt -check infra/terraform/`, `tflint --config=linters/.tflint.hcl infra/terraform/live/prod`, `terraform test` | Formatacao canonica, zero alertas no TFLint e suites `terraform test` aprovadas. |
| **Kubernetes (`infra/kubernetes/`)** | `kustomize build infra/kubernetes/overlays/prod | kubeconform -strict -summary` | Build Kustomize integro e 100% dos recursos aprovados no schema estrito do Kubeconform. |
| **Seguranca IaC e Docker** | `trivy config infra/docker`, `trivy config infra/kubernetes`, `tfsec infra/terraform` | Zero misconfigurations de severidade **HIGH** ou **CRITICAL**. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer alteracao de Cloud Ops ou IaC que apresente:

1. Codigo Terraform fora do padrao `terraform fmt -check`, sem validacao contra `linters/.tflint.hcl` ou alteracao em `infra/terraform/modules/` sem aprovacao em `terraform test`.
2. Manifestos em `infra/kubernetes/` que falhem na renderizacao `kustomize build infra/kubernetes/overlays/prod` ou apresentem erros no `kubeconform -strict -summary`.
3. Qualquer misconfiguration de severidade alta ou critica apontada por `trivy config infra/docker`, `trivy config infra/kubernetes` ou `tfsec infra/terraform`, ou supressao injustificada (`#tfsec:ignore` / `trivy:ignore`).
4. Uso de `ARM_CLIENT_SECRET`, segredos estaticos em workflows `.github/workflows/` ou divergencia entre os comandos da esteira remota e os portoes locais do `Makefile`.
5. Comentarios explicativos em arquivos `.tf`, `.yaml` ou `Dockerfile`, ou uso de emojis.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de alterar modulos Terraform, manifestos Kubernetes, Dockerfiles ou workflows CI/CD, consulte `AGENTS.md`, `docs/azure.md`, `docs/operations.md`, `docs/infra-docker.md`, `.agents/rules/mcs-senior-cloud.mdc`, `.agents/rules/mcs-infra.mdc` e `.agents/rules/mcs-cicd.mdc`. Ao concluir no **WSL Linux**:

1. Execute `make app-lint`, `make app-validate`, `make app-security` e **Actionlint** (quando `.github/workflows/` for alterado).
2. Execute `python app/scripts/operations/clean_workspace.py --stage clean` e verifique `git status` confirmando ausencia de arquivos de estado local (`.terraform/`, `*.tfstate`, `.env`).
3. Sincronize `docs/azure.md`, `docs/operations.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** (`infra` ou `docker`, incluindo `[skip-cd]` no cabecalho quando aplicavel) validado por `linters/commitlint.config.mjs`.