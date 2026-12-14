# Documentação técnica do Minecraft Core Server

Servidor Forge em Docker e AKS. A aplicação Python sincroniza os mods pelo manifesto do servidor.

## Por onde começar

- [README do projeto](../README.md)
- [Arquitetura](arquitetura.md)
- [Estrutura do repositório](structure.md)
- [Convenções do repositório](repository-conventions.md)
- [Scripts](../scripts/README.md) e [ferramentas](../tools/README.md)

## Harness de IA

- [Contrato do projeto](../AGENTS.md)
- [Prompt-modelo compartilhado](../prompt-model.md)
- [Cobertura de agentes e gates de CI](agent-coverage.md)

## Engenharia e qualidade

- [Critérios de engenharia sênior](engineering-senior-bar.md)
- [Engenharia Python](engineering-python.md)
- [Dependências Python](engineering-python-deps.md)
- [Manutenção do repositório](engineering-repo-hygiene.md)
- [Sincronização de código, contratos e documentação](engineering-surface-sync.md)
- [Logging](engineering-logging.md)
- [Diretrizes para agentes de IA](llm-engineering-doctrine.md)

## Operação e infraestrutura

- [Arquitetura da stack Azure e AKS](architecture.md)
- [Ambiente Docker](infra-docker.md)
- [Configuração do servidor](configuration.md)
- [Operação na Azure](azure.md)
- [Anotações Kubernetes](annotations.md)
- [Acesso, DNS e hostname](access-and-hostname.md)
- [CI/CD e infraestrutura](devops.md)
- [Operação e diagnóstico](operations.md)

## Recursos Azure (producao)

| Recurso | Nome |
|---------|------|
| Regiao | `brazilsouth` |
| Resource group | `rg-minecraft-server-prod` |
| VNet | `vnet-minecraft-server-prod-bs` |
| AKS | `aks-minecraft-server-prod` |
| Imagens | `ghcr.io/victorh-silveira/minecraft-core-server` (GHCR) |
| Storage account | `stminecraftserverprod001` (container `tfstate`) |

## Recursos Kubernetes (producao)

| Recurso | Nome | Namespace |
|---------|------|-----------|
| Namespace | `minecraft-server-prod` | — |
| StatefulSet | `mc-server` | `minecraft-server-prod` |
| PVC | `mc-data` (8Gi, Retain) | `minecraft-server-prod` |
| Service jogo | `mc-server-game` (LoadBalancer :25565) | `minecraft-server-prod` |
| Service RCON | `mc-server-rcon` (ClusterIP :25575) | `minecraft-server-prod` |
| PDB / Quota | `mc-server-pdb`, LimitRange, ResourceQuota | `minecraft-server-prod` |

Metadados operacionais: annotations `minecraft-server.io/*` — [annotations.md](annotations.md).

## Layout do monorepo

| Pasta | Conteudo |
|-------|----------|
| `infra/docker/` | Imagem e Compose local |
| `infra/kubernetes/base/` | Manifestos K8s reutilizaveis |
| `infra/kubernetes/overlays/prod/` | Patch de producao (recursos, DNS LB, annotations) |
| `infra/terraform/modules/` | Modulos `aks`, `network`; `label` so para `terraform test` |
| `infra/terraform/live/prod/` | Stack de producao |
| `app/src/` | Codigo hexagonal (domain, application, infrastructure, presentation) |
| `app/runtime/` | Mundo, configs, mods, plugins, logs, database |
| `app/scripts/bash/` | `deploy-aks.sh`, `test-aks.sh`, operacao Docker/AKS |
| `app/scripts/operations/` | Orquestrador de qualidade |
| `docs/` | Esta documentacao |
| `linters/` | commitlint, tflint, tfsec, git-hooks |
| `.agents/rules/` | Rules versionadas para agentes (`mcs-*.mdc`) |
| [Catálogo de skills](../AGENTS.md#skills-globais-e-economia-de-tokens) | Skills globais por área |
| `.agents/agents/` | Subagentes senior (`mcs-senior-*.md`) |
| `.agents/mcp.json` | Configuracao canonica de MCP servers |

## Histórico

- [Changelog](CHANGELOG.md)
