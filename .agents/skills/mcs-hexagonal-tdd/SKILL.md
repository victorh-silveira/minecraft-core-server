---
name: mcs-hexagonal-tdd
description: >-
  Implementa alteracoes e novas funcionalidades no codigo Python utilizando Arquitetura
  Hexagonal e Desenvolvimento Orientado a Testes (TDD). Use when creating or modifying
  entities, value objects, domain services, use cases, ports, adapters, or CLI commands.
---

# Habilidade: mcs-hexagonal-tdd — Minecraft Core Server

Habilidade operacional obrigatoria para concepcao, implementacao e refatoracao de codigo Python no repositorio **Minecraft Core Server**. Governa a aplicacao conjunta da **Arquitetura Hexagonal (Ports & Adapters)** e do ciclo **Desenvolvimento Orientado a Testes (TDD)** de dentro para fora (`domain` -> `application` -> `infrastructure` -> `presentation`), em conformidade com `AGENTS.md`, `docs/arquitetura.md`, `docs/engineering-senior-bar.md`, `.agents/rules/mcs-hexagonal.mdc`, `.agents/rules/mcs-domain-pure.mdc`, `.agents/rules/mcs-testing.mdc` e `.agents/rules/mcs-python-senior.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Soberania do Nucleo e Fluxo Test-First:** Toda mudanca comportamental nasce a partir de testes automatizados escritos antes da implementacao, evoluindo de dentro para fora sem jamais inverter a direcao das dependencias (`presentation` / `infrastructure` -> `application` -> `domain`).
- **Desacoplamento por Contratos Estruturais (`typing.Protocol`):** Casos de uso dependem exclusivamente de entidades/value objects do dominio e de portas declaradas como `typing.Protocol` em `app/src/application/ports/`, recebidas por injecao explicita no construtor.
- **Protecao da Fronteira de Dados (DTOs):** Payloads externos (HTTP/JSON da API Modrinth, arquivos de configuracao ou disco) sao deserializados e normalizados em DTOs internos dentro de `app/src/infrastructure/adapters/` antes de instanciar qualquer entidade de dominio.
- **Composition Root Unico:** A leitura de configuracoes (`Settings`), a instanciacao de adaptadores concretos e a montagem dos casos de uso ocorrem exclusivamente em `app/src/presentation/cli/main.py`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos e validacoes executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em docstrings, documentacao e commits, **zero comentarios** no codigo-fonte, tipagem estrita (`Mypy --strict`) e **zero emojis**.

---

## 2. Hard Gates da Habilidade (Inviolaveis)

Nenhuma implementacao Python pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Pureza de `app/src/domain/entities/`** | Entidades, value objects e domain services permanecem 100% puros (apenas `stdlib`), imutaveis (`@dataclass(frozen=True)`), auto-validados no construtor (`__post_init__`) e sem chamadas de log. |
| **Ports via `typing.Protocol`** | Contratos de saida residem em `app/src/application/ports/` definidos exclusivamente como `typing.Protocol`. |
| **Injecao de Dependencia em Use Cases** | Casos de uso em `app/src/application/use_cases/` recebem todas as portas via injecao no construtor, sem instanciar adaptadores concretos nem emitir logs. |
| **Isolamento de DTOs nos Adapters** | Adaptadores em `app/src/infrastructure/adapters/` convertem payloads externos em DTOs internos e tratam excecoes especificas (`requests.RequestException`, `json.JSONDecodeError`, `OSError`) antes de instanciar entidades de dominio. |
| **Composition Root em `cli/main.py`** | A conexao de `Settings`, instanciacao de adaptadores e injecao nos casos de uso ocorre exclusivamente em `app/src/presentation/cli/main.py`. |
| **Piramide de Testes e Dubles** | Testes unitarios de dominio sem mocks; testes unitarios de aplicacao com fakes em memoria; testes de integracao/infraestrutura com transportes controlados; testes de apresentacao validando CLI e composition root. |
| **Cobertura Branch 100%** | Cobertura **branch** estritamente igual a **100%** nas quatro camadas (`domain`, `application`, `infrastructure`, `presentation`) sob `make app-test`. |
| **Teto de Modularidade (300 Linhas)** | Nenhum arquivo Python em `app/src/**/*.py`, `app/tests/**/*.py` ou `run.py` pode exceder **300 linhas**. |
| **Tipagem Estrita e Zero Comentarios** | Aprovacao limpa em `Mypy` (`strict = true`), `Ruff`, `Vulture` e `Pylint`, com **zero comentarios** no codigo-fonte e **zero emojis**. |

---

## 3. Procedimento Operacional Passo a Passo (Ciclo TDD por Camada)

Execute obrigatoriamente as cinco etapas abaixo na ordem definida:

### Etapa 1: Modelagem no Dominio (`app/src/domain/entities/`)
1. Crie ou altere entidades, value objects e servicos de dominio em `app/src/domain/entities/` utilizando estruturas imutaveis (`@dataclass(frozen=True)`).
2. Implemente todas as validacoes de regras de negocio e invariantes no construtor (`__post_init__`), lancando excecoes semanticas proprias do dominio em caso de violacao.
3. Escreva testes unitarios puros em `app/tests/unit/domain/` cobrindo fluxos validos, limites e violacoes de invariantes **sem utilizar mocks**.

### Etapa 2: Casos de Uso e Portas na Aplicacao (`app/src/application/`)
1. Defina os contratos de saida (Ports) em `app/src/application/ports/` utilizando `typing.Protocol` com assinaturas tipadas exclusivamente sobre tipos de dominio e `stdlib`.
2. Implemente o caso de uso em `app/src/application/use_cases/`, recebendo as portas via injecao explicita no construtor (`__init__`) e orquestrando regras sem I/O direto nem chamadas de log.
3. Escreva testes unitarios em `app/tests/unit/application/` utilizando **implementacoes fake em memoria** das portas, evitando mocks acoplados a chamadas internas.

### Etapa 3: Adaptadores Concretos na Infraestrutura (`app/src/infrastructure/adapters/`)
1. Implemente o adaptador concreto em `app/src/infrastructure/adapters/`, encapsulando chamadas ao cliente HTTP homologado (`requests`), leitura/gravacao em `app/runtime/`, validacao de hash SHA-256, retries e telemetria via `log_event`.
2. Isole a conversao de payloads externos (JSON/HTTP/arquivo) em DTOs internos tipados e trate excecoes especificas (`requests.RequestException`, `json.JSONDecodeError`, `OSError`) antes de instanciar entidades de dominio.
3. Adicione testes de integracao em `app/tests/integration/` ou unitarios em `app/tests/unit/infrastructure/` cobrindo cenarios de sucesso, divergencia de integridade e falhas de rede/I-O com transportes controlados.

### Etapa 4: Composition Root na Camada Presentation (`app/src/presentation/cli/main.py`)
1. Conecte as configuracoes (`Settings`), instancie os adaptadores concretos de infraestrutura e injete-os no construtor do caso de uso exclusivamente em `app/src/presentation/cli/main.py`.
2. Valide o parse de argumentos, codigos de saida e integracao completa do Composition Root criando testes dedicados em `app/tests/unit/presentation/`.

### Etapa 5: Validacao de Conformidade (WSL Linux)
1. Execute no terminal **WSL Linux** a sequencia de validacao:
   ```bash
   make app-lint
   make app-validate
   make app-test
   ```
2. Confirme nas evidencias de saida que a cobertura **branch** permaneceu em **100%** nas quatro camadas e que nenhum arquivo ultrapassa **300 linhas**.

### Mapa Consolidado de Artefatos por Etapa

| Etapa | Codigo de Producao | Suite de Testes | Politica de Isolamento |
| :--- | :--- | :--- | :--- |
| **1. Dominio** | `app/src/domain/entities/` | `app/tests/unit/domain/` | Zero imports externos, zero logs, zero mocks. |
| **2. Aplicacao** | `app/src/application/ports/` e `app/src/application/use_cases/` | `app/tests/unit/application/` | Ports via `typing.Protocol`; testes com fakes em memoria. |
| **3. Infraestrutura** | `app/src/infrastructure/adapters/` | `app/tests/integration/` e `app/tests/unit/infrastructure/` | DTOs internos isolando payloads externos; transportes controlados. |
| **4. Apresentacao** | `app/src/presentation/cli/main.py` | `app/tests/unit/presentation/` | Composition Root conectando `Settings`, adapters e use cases. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer entrega que apresente:

1. Implementacao de codigo em `app/src/` antes da criacao ou atualizacao dos testes correspondentes em `app/tests/`.
2. Payloads brutos de API ou dicionarios JSON externos passados diretamente para construtores de entidades em `app/src/domain/entities/` sem conversao previa em DTOs internos nos adaptadores.
3. Instanciacao de adaptadores concretos ou leitura de `Settings` dentro de `use_cases/` ou fora de `app/src/presentation/cli/main.py`.
4. Uso de mocks em `app/tests/unit/domain/` ou mocks acoplados a ordem interna de chamadas em `app/tests/unit/application/` em vez de fakes em memoria.
5. Chamadas de logging dentro de `domain/` ou `application/`, arquivos excedendo **300 linhas**, comentarios no codigo-fonte ou cobertura branch inferior a **100%**.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de iniciar qualquer ciclo de desenvolvimento, consulte `AGENTS.md`, `docs/arquitetura.md`, `docs/engineering-senior-bar.md`, `.agents/rules/mcs-hexagonal.mdc`, `.agents/rules/mcs-domain-pure.mdc` e `.agents/rules/mcs-testing.mdc`. Ao concluir a implementacao no **WSL Linux**:

1. Execute `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e `make app-build`.
2. Execute `python app/scripts/operations/clean_workspace.py --stage clean` e verifique `git status`.
3. Sincronize `docs/` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.