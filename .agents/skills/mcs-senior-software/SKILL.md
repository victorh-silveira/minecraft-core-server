---
name: mcs-senior-software
description: >-
  Aplica os padroes de Engenharia de Software Senior na implementacao de codigo Python
  (padrao hexagonal, inversao de dependencias, TDD rigoroso, tipagem estrita e resiliencia).
  Use when designing new modules, refactoring use cases, or implementing complex adapters.
---

# Habilidade: mcs-senior-software — Minecraft Core Server

Habilidade operacional obrigatoria para o desenho arquitetural, implementacao de modulos complexos, refatoracao de casos de uso e construcao de adaptadores resilientes em Python (**Python 3.13+**) no repositorio **Minecraft Core Server**. Governa a aplicacao rigorosa do **Principio da Inversao de Dependencias (DIP)** via `typing.Protocol`, o isolamento de respostas externas em DTOs e mappers dedicados (`modrinth_mapper.py`), a modelagem imutavel de entidades de dominio (`@dataclass(frozen=True)`), a resiliencia de rede na borda (timeouts explicitos, backoff exponencial e encapsulamento de excecoes) e a tipagem estrita livre de `# type: ignore` sob `Mypy`, em conformidade com `AGENTS.md`, `docs/arquitetura.md`, `docs/engineering-senior-bar.md`, `.agents/rules/mcs-hexagonal.mdc`, `.agents/rules/mcs-domain-pure.mdc`, `.agents/rules/mcs-python-senior.mdc`, `.agents/rules/mcs-senior-posture.mdc` e `.agents/rules/mcs-testing.mdc`.

---

## 1. Identidade, Autoridade e Principios

- **Inversao de Dependencias Estrita (DIP):** Casos de uso em `app/src/application/use_cases/` dependem exclusivamente de entidades/value objects do dominio e de abstracoes definidas como `typing.Protocol` em `app/src/application/ports/`, nunca instanciando nem importando classes concretas de `app/src/infrastructure/`.
- **Isolamento de Modelos Externos via DTOs e Mappers (`modrinth_mapper.py`):** Payloads brutos de APIs externas (como a API Modrinth) sao interceptados e traduzidos em DTOs internos ou mappers dedicados (`modrinth_mapper.py`) dentro da camada de infraestrutura antes de construir qualquer entidade de dominio, impedindo vazamento de esquemas de terceiros para `application` ou `domain`.
- **Imutabilidade e Mutacao Controlada no Dominio:** Entidades e value objects em `app/src/domain/` sao modelados preferencialmente como estruturas totalmente imutaveis via `@dataclass(frozen=True)` (ou expoem apenas metodos de transicao controlada com validacao de invariantes), mantendo pureza estrita de `stdlib`.
- **Resiliencia de I/O e Encapsulamento de Falhas na Borda:** Adaptadores de rede em `app/src/infrastructure/adapters/` implementam timeouts explicitos, politica de backoff exponencial e tratamento robusto de quedas de conexao (`requests.RequestException`, `json.JSONDecodeError`), convertendo erros tecnicos em excecoes semanticas de aplicacao sem expor detalhes internos do cliente HTTP (`requests`) as camadas superiores.
- **Tipagem Estatica Rigorosa (`Mypy --strict`):** Todo o codigo de producao e testes mantem tipagem estrita validada por `mypy --config-file app/pyproject.toml src tests`, proibindo supressoes paliativas como `# type: ignore` ou `# noqa`.
- **Execucao Exclusiva em WSL Linux e Higiene Visual:** Todos os comandos de validacao, lint e testes executam exclusivamente no **WSL Linux**; **PT-BR** obrigatorio em docstrings, documentacao e commits, **zero comentarios** no codigo-fonte e **zero emojis**.

---

## 2. Hard Gates de Engenharia de Software Senior (Inviolaveis)

Nenhuma alteracao estrutural, refatoracao de caso de uso ou implementacao de adaptador pode ser considerada concluida se violar qualquer gate abaixo:

| Gate | Regra Estrita |
| :--- | :--- |
| **Inversao de Dependencias (`typing.Protocol`)** | Use cases dependem exclusivamente de abstracoes (`typing.Protocol`), nunca de implementacoes concretas; nenhuma classe de infraestrutura pode ser instanciada diretamente dentro de um caso de uso. |
| **Mapeamento e Isolamento (`modrinth_mapper.py`)** | Respostas de APIs externas (como Modrinth) devem ser convertidas em DTOs internos ou mappers dedicados (`modrinth_mapper.py`) dentro de `infrastructure`, isolando modelos de terceiros do nucleo. |
| **Imutabilidade de Entidades de Dominio** | Entidades de dominio devem ser totalmente imutaveis via `@dataclass(frozen=True)` ou expor exclusivamente metodos de mutacao controlada com invariantes protegidas em `stdlib`. |
| **Resiliencia de Rede na Borda** | Adaptadores de rede devem configurar timeouts explicitos, backoff exponencial e tratamento robusto de conexoes caidas (`requests.RequestException`). |
| **Encapsulamento de Excecoes HTTP** | Erros de rede e deserializacao devem ser encapsulados em excecoes semanticas de aplicacao na borda de `infrastructure`, sem vazar detalhes internos do cliente HTTP (`requests`) para `application` ou `domain`. |
| **Tipagem Estrita Sem `# type: ignore`** | Execucao limpa de `mypy --config-file app/pyproject.toml src tests` (`make app-validate`) com `strict = true` e zero diretivas `# type: ignore`. |
| **Teto de Modularidade (300 Linhas)** | Nenhum arquivo em `app/src/**/*.py`, `app/tests/**/*.py` ou `run.py` pode ultrapassar **300 linhas**, decompondo responsabilidades em mappers, value objects e servicos coesos. |
| **Cobertura Branch 100% (TDD)** | Cobertura **branch** estritamente igual a **100%** nas quatro camadas (`domain`, `application`, `infrastructure`, `presentation`) sob `make app-test`. |
| **Zero Comentarios e Zero Emojis** | Proibido inserir comentarios explicativos no codigo-fonte e proibido o uso de emojis em docstrings, mensagens de erro ou commits. |

---

## 3. Procedimento Operacional Passo a Passo

Execute obrigatoriamente as quatro etapas abaixo no terminal **WSL Linux**:

### Etapa 1: Modelagem Imutavel no Dominio (`app/src/domain/`)
1. Projete entidades e value objects utilizando `@dataclass(frozen=True)` (ou metodos explicitos de mutacao controlada quando o ciclo de vida exigir), validando todas as invariantes no construtor (`__post_init__`) apenas com a biblioteca padrao (`stdlib`).
2. Escreva testes unitarios puros em `app/tests/unit/domain/` cobrindo estados validos, transicoes e violacoes de invariantes sem utilizar mocks.

### Etapa 2: Contratos Abstratos e Casos de Uso (`app/src/application/`)
1. Declare os contratos de integracao em `app/src/application/ports/` utilizando exclusivamente `typing.Protocol` com assinaturas ancoradas em tipos de dominio e `stdlib`.
2. Implemente ou refatore o caso de uso em `app/src/application/use_cases/`, recebendo todas as portas via injecao no construtor e garantindo que nenhuma classe de infraestrutura seja importada ou instanciada internamente.
3. Escreva testes unitarios em `app/tests/unit/application/` usando fakes em memoria que implementam os `Protocol` definidos.

### Etapa 3: Mappers Dedicados e Resiliencia de I/O (`app/src/infrastructure/`)
1. Implemente mappers dedicados (como `modrinth_mapper.py`) e DTOs internos para converter payloads brutos de APIs externas em entidades de dominio validadas, isolando esquemas externos do nucleo.
2. Nos adaptadores de rede, configure obrigatoriamente:
   - Timeouts explicitos em todas as requisicoes HTTP (`requests`).
   - Estrategia de backoff exponencial para falhas transitorias de rede ou indisponibilidade remota.
   - Tratamento especifico de excecoes (`requests.RequestException`, `json.JSONDecodeError`), convertendo-as em excecoes semanticas de aplicacao (`raise ErroAplicacao(...) from exc`) sem expor tipos ou detalhes internos do cliente HTTP as camadas superiores.
3. Valide cenarios de sucesso, payload malformado, timeout, retentativas com backoff e queda de conexao em `app/tests/unit/infrastructure/` e `app/tests/integration/` com transportes controlados.

### Etapa 4: Validacao Continua de Tipagem e Qualidade (WSL Linux)
1. Execute no terminal **WSL Linux** a verificacao estrita de tipagem do `Mypy` livre de `# type: ignore`:
   ```bash
   mypy --config-file app/pyproject.toml src tests
   ```
2. Execute a cadeia completa de portoes de qualidade para confirmar conformidade integral:
   ```bash
   make app-lint
   make app-validate
   make app-security
   make app-test
   ```

### Matriz Consolidada de Design e Verificacao

| Pilar Tecnico | Camada / Artefato | Mecanismo Canonico | Criterio de Aceitacao |
| :--- | :--- | :--- | :--- |
| **Inversao de Dependencias** | `app/src/application/ports/` e `use_cases/` | `typing.Protocol` injetado via `__init__` | Zero imports ou instanciacoes de `infrastructure` nos casos de uso. |
| **Isolamento de Payloads** | `app/src/infrastructure/` (`modrinth_mapper.py`) | DTOs internos e mappers dedicados | Modelos externos traduzidos antes de instanciar entidades de dominio. |
| **Modelagem de Dominio** | `app/src/domain/entities/` | `@dataclass(frozen=True)` e mutacao controlada | Pureza de `stdlib`, invariantes protegidas e zero mocks nos testes de dominio. |
| **Resiliencia de Rede** | `app/src/infrastructure/adapters/` | Timeout explicito + backoff exponencial + traducao de excecao | Falhas HTTP encapsuladas em excecoes de aplicacao sem vazar `requests`. |
| **Seguranca de Tipos** | `app/src/` e `app/tests/` | `mypy --config-file app/pyproject.toml src tests` | Zero alertas sob `strict = true` e zero uso de `# type: ignore`. |

---

## 4. Anti-Padroes Bloqueados em Revisao

Rejeite imediatamente qualquer codigo ou refatoracao que apresente:

1. Instanciacao direta de adaptadores de rede, disco ou configuracao dentro de casos de uso em `app/src/application/use_cases/`.
2. Passagem direta de dicionarios JSON brutos da API Modrinth para construtores de entidades de dominio sem conversao via DTOs ou mappers dedicados (`modrinth_mapper.py`).
3. Chamadas HTTP sem timeout explicito, ausencia de backoff exponencial em falhas transitorias ou vazamento de `requests.RequestException` / cabecalhos HTTP para `application` ou `presentation`.
4. Uso de `# type: ignore`, `# noqa` ou `# pragma: no cover` para contornar falhas de `mypy --config-file app/pyproject.toml src tests` ou queda de cobertura branch abaixo de **100%**.
5. Arquivos ultrapassando **300 linhas**, comentarios explicativos no codigo-fonte ou uso de emojis.

---

## 5. Fontes Canonicas e Protocolo de Fechamento

Antes de desenhar novos modulos, refatorar casos de uso ou implementar adaptadores complexos, consulte `AGENTS.md`, `docs/arquitetura.md`, `docs/engineering-senior-bar.md`, `.agents/rules/mcs-hexagonal.mdc`, `.agents/rules/mcs-domain-pure.mdc`, `.agents/rules/mcs-python-senior.mdc` e `.agents/rules/mcs-senior-posture.mdc`. Ao concluir no **WSL Linux**:

1. Execute `mypy --config-file app/pyproject.toml src tests` confirmando zero alertas e ausencia de `# type: ignore`.
2. Execute `make app-lint`, `make app-validate`, `make app-security`, `make app-test` e `make app-build`, garantindo **100% de cobertura branch** e teto de **300 linhas** por arquivo.
3. Execute `python app/scripts/operations/clean_workspace.py --stage clean`, verifique `git status`, sincronize `docs/arquitetura.md` e `AGENTS.md` conforme `.agents/rules/mcs-surface-sync.mdc` e finalize com Conventional Commit em **PT-BR** validado por `linters/commitlint.config.mjs`.