# ==============================================================================
#                 MINECRAFT CORE SERVER - CORE MATRIX MAKEFILE
# ==============================================================================

SHELL := /bin/bash
PROJECT_TITLE := MINECRAFT CORE SERVER
REPO_ROOT := $(CURDIR)
APP_DIR := app

PYTHON ?= $(if $(wildcard .venv/bin/python),.venv/bin/python,python3)
CI_PYTHON ?= $(PYTHON)
CI_WORKSPACE = $(CI_PYTHON) app/scripts/operations/clean_workspace.py

QUALITY_PYPROJECT := app/pyproject.toml
QUALITY_PYTHON_PIN := app/.python-version
QUALITY_CLEAN_AREA := all
QUALITY_GATE_TARGETS := \
	gate-python-lint gate-python-validate gate-python-security gate-python-test gate-python-build \
	gate-docker-lint gate-docker-validate gate-docker-security gate-docker-test gate-docker-build \
	gate-kubernetes-lint gate-kubernetes-validate gate-kubernetes-security gate-kubernetes-test gate-kubernetes-build \
	gate-terraform-lint gate-terraform-validate gate-terraform-security gate-terraform-test gate-terraform-build \
	gate-github-lint gate-github-validate gate-github-security gate-github-test gate-github-build \
	gate-scripts-lint gate-scripts-validate gate-scripts-security gate-scripts-test gate-scripts-build \
	gate-workflows-lint

COMPOSE_FILE := infra/docker/docker-compose.yml
ENV_FILE := infra/docker/.env
COMPOSE := docker compose -f $(COMPOSE_FILE)
COMPOSE_FLAGS := --env-file $(ENV_FILE)
SERVICE := mc-server
CONTAINER := minecraft_core_server
TF_LIVE := infra/terraform/live/prod
DOCKER_LOGS_TAIL ?= all

RUN_LINUX := bash $(APP_DIR)/scripts/bash/run-in-linux-env.sh
DEV_ENV := $(RUN_LINUX) bash $(APP_DIR)/scripts/bash/run-in-dev-env.sh
CI_INFRA := $(RUN_LINUX) bash $(APP_DIR)/scripts/bash/ci-infra-local.sh

GREEN  := \033[1;32m
YELLOW := \033[1;33m
BLUE   := \033[1;34m
CYAN   := \033[1;36m
RED    := \033[1;31m
RESET  := \033[0m

.DEFAULT_GOAL := help

.PHONY: help app-install app-run app-lint app-validate app-security app-test app-build app-clean \
        app-setup app-pre-commit app-pre-commit-run \
        install run lint validate security test build clean pre-commit pre-commit-install dev-deps \
        ci-fmt ci-lint ci-validate-infra ci-infra ci-pre-push ci-test ci-validate terraform-plan \
        docker-env-check docker-sync-mods docker-build docker-up docker-down docker-restart \
        docker-logs docker-ps docker-shell docker-sh docker-clean docker-rebuild docker-smoke docker-test \
        k8s-deploy k8s-apply k8s-annotate k8s-test \
        ci-local ci-quality ci-commitlint ci-python ci-docker ci-kubernetes ci-terraform ci-github ci-scripts ci-workflows $(QUALITY_GATE_TARGETS)

help:
	@printf '$(BLUE)========================================================================$(RESET)\n'
	@printf '$(GREEN)  $(PROJECT_TITLE) - MENU DE AJUDA$(RESET)\n'
	@printf '$(BLUE)========================================================================$(RESET)\n'
	@printf 'Uso: $(CYAN)make <comando>$(RESET)\n'
	@printf '\n$(YELLOW)App:$(RESET)\n'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-install' 'Valida dependencias Python no .venv'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-run' 'Sync de mods via manifesto (run.py)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-setup' 'Instala dependencias e configura hooks Git'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-clean' 'Limpa caches e artefatos locais'
	@printf '\n$(YELLOW)Qualidade & CI/CD:$(RESET)\n'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-lint' 'Lint crash-first (Python, Docker, K8s, Terraform, GitHub, Scripts)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-validate' 'Validate crash-first da matriz'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-security' 'Seguranca crash-first da matriz'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-test' 'Testes crash-first da matriz + cobertura 100%'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-build' 'Build crash-first da matriz'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-pre-commit' 'Instala e valida githooks pre-commit'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'app-pre-commit-run' 'Executa pre-commit em todos os arquivos'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'ci-quality' 'Executa os gates tecnicos do pre-commit e do CI'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'ci-local' 'Executa todos os gates exigidos pelo CI'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'clean-workspace' 'Executa uma etapa (ex: AREA=python STAGE=test)'
	@printf '\n$(YELLOW)Docker:$(RESET)\n'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-up' 'Valida manifesto, build e sobe o servidor Forge'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-down' 'Para os containers (preserva bind mounts)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-restart' 'Reinicia o servico (preserva dados)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-rebuild' 'Rebuild sem cache e recreate (preserva mundo/dados)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-ps' 'Exibe o status atual dos containers'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-logs' 'Exibe logs (DOCKER_LOGS_TAIL=..., F=1)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-smoke' 'Smoke local, LAN, WAN/ipify e DNS'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-shell' 'Abre shell no container mc-server'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'docker-clean' 'DESTRUTIVO - remove containers, redes e volumes'
	@printf '\n$(YELLOW)Kubernetes / Terraform:$(RESET)\n'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'terraform-plan' 'Executa terraform init e plan em prod'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'k8s-deploy' 'Deploy AKS (IMAGE_DIGEST, RCON_PASSWORD)'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'k8s-apply' 'Deploy AKS exigindo IMAGE_DIGEST=sha256:...'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'k8s-annotate' 'Atualiza annotations de conectividade'
	@printf '  $(GREEN)%-24s$(RESET) %s\n' 'k8s-test' 'Diagnostico pos-deploy no AKS'
	@printf '$(BLUE)========================================================================$(RESET)\n'

# ------------------------------------------------------------------------------
# App & Hooks
# ------------------------------------------------------------------------------
app-install:
	$(DEV_ENV) python -c "import ruff, pytest, pre_commit, mypy, interrogate; print('Dependencias Python OK')"

app-run: app-install
	$(DEV_ENV) bash -lc "python run.py"

app-setup: app-install app-pre-commit

app-pre-commit: app-install
	$(DEV_ENV) pre-commit install
	$(DEV_ENV) pre-commit install --hook-type commit-msg
	@chmod +x linters/git-hooks/commit-msg linters/git-hooks/commitlint-fast.sh 2>/dev/null || true

app-pre-commit-run: app-install
	$(DEV_ENV) pre-commit run --all-files -c .pre-commit-config.yaml

# Aliases de Compatibilidade
install: app-install
run: app-run
lint: app-lint
validate: app-validate
security: app-security
test: app-test
build: app-build
clean: app-clean
pre-commit: app-pre-commit
pre-commit-install: app-pre-commit
dev-deps: app-install

# ------------------------------------------------------------------------------
# Infra & Terraform
# ------------------------------------------------------------------------------
ci-fmt: app-install
	$(CI_INFRA) fmt
	$(DEV_ENV) python -m ruff format --config $(APP_DIR)/pyproject.toml $(APP_DIR)/src $(APP_DIR)/tests $(APP_DIR)/scripts run.py

ci-lint: app-pre-commit-run
ci-validate-infra:
	$(CI_INFRA) validate

ci-infra: ci-fmt
	$(CI_INFRA) lint
	$(CI_INFRA) security
	$(CI_INFRA) test
	$(CI_INFRA) validate
	$(CI_INFRA) build

ci-pre-push: ci-quality
ci-test: app-test
ci-validate: app-validate app-test app-security

terraform-plan:
	@test -f $(TF_LIVE)/terraform.tfvars || (echo "Crie $(TF_LIVE)/terraform.tfvars a partir do .example" && exit 1)
	$(RUN_LINUX) bash -lc "cd $(TF_LIVE) && terraform init -input=false && terraform plan -input=false"

# ------------------------------------------------------------------------------
# Docker
# ------------------------------------------------------------------------------
docker-env-check:
	@test -f $(ENV_FILE) || (echo "Copie infra/docker/.env.example para $(ENV_FILE)" && exit 1)

docker-sync-mods: app-run

docker-build: docker-env-check
	$(RUN_LINUX) bash -lc "BUILD_DATE=\$$(date -u +%Y-%m-%dT%H:%M:%SZ) VCS_REF=\$$(git rev-parse --short HEAD 2>/dev/null || echo local) $(COMPOSE) $(COMPOSE_FLAGS) build --pull $(SERVICE)"

docker-up: docker-env-check docker-sync-mods
	@echo -e "$(BLUE)========================================================================$(RESET)"
	@echo -e "$(GREEN)  docker-up · mc-server (valida manifesto + build + up)$(RESET)"
	@echo -e "$(BLUE)========================================================================$(RESET)"
	$(RUN_LINUX) bash $(APP_DIR)/scripts/bash/docker-compose-up.sh

docker-rebuild: docker-env-check docker-sync-mods
	@echo -e "$(BLUE)========================================================================$(RESET)"
	@echo -e "$(GREEN)  docker-rebuild · mc-server (no-cache + recreate)$(RESET)"
	@echo -e "$(BLUE)========================================================================$(RESET)"
	$(RUN_LINUX) bash -lc "DOCKER_REBUILD=1 bash $(APP_DIR)/scripts/bash/docker-compose-up.sh"

docker-down: docker-env-check
	@echo -e "$(BLUE)========================================================================$(RESET)"
	@echo -e "$(GREEN)  docker-down · parando stack (bind mounts preservados)$(RESET)"
	@echo -e "$(BLUE)========================================================================$(RESET)"
	$(RUN_LINUX) $(COMPOSE) $(COMPOSE_FLAGS) down --remove-orphans

docker-restart: docker-env-check
	$(RUN_LINUX) $(COMPOSE) $(COMPOSE_FLAGS) restart $(SERVICE)

docker-ps: docker-env-check
	$(RUN_LINUX) $(COMPOSE) $(COMPOSE_FLAGS) ps

docker-logs: docker-env-check
	$(RUN_LINUX) $(COMPOSE) $(COMPOSE_FLAGS) logs --tail=$(DOCKER_LOGS_TAIL) $(if $(F),-f,) $(SERVICE)

docker-shell: docker-env-check
	$(RUN_LINUX) docker exec -it $(CONTAINER) /bin/bash || docker exec -it $(CONTAINER) /bin/sh

docker-sh: docker-shell

docker-smoke: docker-env-check
	$(RUN_LINUX) bash $(APP_DIR)/scripts/bash/test-docker.sh

docker-test: docker-smoke

docker-clean: docker-env-check
	@echo -e "$(RED)  docker-clean · remove containers, redes e volumes do projeto (mundo em app/runtime/world permanece)$(RESET)"
	$(RUN_LINUX) bash -lc "$(COMPOSE) $(COMPOSE_FLAGS) down --remove-orphans -v"

# ------------------------------------------------------------------------------
# Azure AKS
# ------------------------------------------------------------------------------
k8s-deploy:
	$(RUN_LINUX) bash $(APP_DIR)/scripts/bash/deploy-aks.sh

k8s-apply:
	$(RUN_LINUX) bash -lc 'set -euo pipefail; \
		if [[ -z "$${IMAGE_DIGEST:-}" ]]; then \
			echo "[ERRO] Defina IMAGE_DIGEST=sha256:... (equivale a make k8s-deploy)"; \
			exit 1; \
		fi; \
		bash app/scripts/bash/deploy-aks.sh'

k8s-annotate:
	$(RUN_LINUX) bash $(APP_DIR)/scripts/bash/atualizar-annotations-k8s.sh

k8s-test:
	$(RUN_LINUX) bash $(APP_DIR)/scripts/bash/test-aks.sh

# ------------------------------------------------------------------------------
# Quality Matrix & CI Gates
# ------------------------------------------------------------------------------
include linters/quality.mk

COMMITLINT = npx --yes -p @commitlint/cli -p @commitlint/config-conventional commitlint --config linters/commitlint.config.mjs

ci-commitlint:
	@set -eo pipefail; if [[ "$$COMMITLINT_PR_TITLE" == 1 ]]; then \
		IFS= read -r title; \
		message=$$(mktemp .commitlint-pr-XXXXXX); \
		trap 'rm -f -- "$$message"' EXIT; \
		printf '%s\n\n%s\n' "$$title" "Validação do assunto do pull request." > "$$message"; \
		$(COMMITLINT) --edit "$$message"; \
	elif [[ "$$COMMITLINT_STDIN" == 1 ]]; then \
		$(COMMITLINT) --verbose; \
	elif [[ -n "$$COMMIT_BASE" ]]; then \
		$(COMMITLINT) --from "$$COMMIT_BASE" --to HEAD --verbose; \
	else \
		$(COMMITLINT) --last --verbose; \
	fi

ci-python: quality-parity
	+@set -e; for gate in gate-python-lint gate-python-validate gate-python-security gate-python-test gate-python-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-docker:
	+@set -e; for gate in gate-docker-lint gate-docker-validate gate-docker-security gate-docker-test gate-docker-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-kubernetes:
	+@set -e; for gate in gate-kubernetes-lint gate-kubernetes-validate gate-kubernetes-security gate-kubernetes-test gate-kubernetes-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-terraform:
	+@set -e; for gate in gate-terraform-lint gate-terraform-validate gate-terraform-security gate-terraform-test gate-terraform-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-github:
	+@set -e; for gate in gate-github-lint gate-github-validate gate-github-security gate-github-test gate-github-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-scripts:
	+@set -e; for gate in gate-scripts-lint gate-scripts-validate gate-scripts-security gate-scripts-test gate-scripts-build; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

ci-workflows:
	+@set -e; for gate in gate-workflows-lint; do \
		$(MAKE) --no-print-directory "$$gate"; \
	done

gate-python-lint: quality-python-version
	$(CI_WORKSPACE) --area python --stage lint

gate-python-validate: quality-python-version
	$(CI_WORKSPACE) --area python --stage validate

gate-python-security: quality-python-version
	$(CI_WORKSPACE) --area python --stage security

gate-python-test: quality-python-version
	$(CI_WORKSPACE) --area python --stage test --coverage-fail-under 100

gate-python-build: quality-python-version
	$(CI_WORKSPACE) --area python --stage build

gate-docker-lint:
	$(CI_WORKSPACE) --area docker --stage lint

gate-docker-validate:
	$(CI_WORKSPACE) --area docker --stage validate

gate-docker-security:
	$(CI_WORKSPACE) --area docker --stage security

gate-docker-test:
	$(CI_WORKSPACE) --area docker --stage test

gate-docker-build:
	$(CI_WORKSPACE) --area docker --stage build
	TRIVY_IMAGE=minecraft-core-server:latest $(CI_WORKSPACE) --area docker --stage security

gate-kubernetes-lint:
	$(CI_WORKSPACE) --area kubernetes --stage lint

gate-kubernetes-validate:
	$(CI_WORKSPACE) --area kubernetes --stage validate

gate-kubernetes-security:
	$(CI_WORKSPACE) --area kubernetes --stage security

gate-kubernetes-test:
	$(CI_WORKSPACE) --area kubernetes --stage test

gate-kubernetes-build:
	$(CI_WORKSPACE) --area kubernetes --stage build

gate-terraform-lint:
	$(CI_WORKSPACE) --area terraform --stage lint

gate-terraform-validate:
	$(CI_WORKSPACE) --area terraform --stage validate

gate-terraform-security:
	$(CI_WORKSPACE) --area terraform --stage security

gate-terraform-test:
	$(CI_WORKSPACE) --area terraform --stage test

gate-terraform-build:
	$(CI_WORKSPACE) --area terraform --stage build

gate-github-lint:
	$(CI_WORKSPACE) --area github --stage lint

gate-github-validate:
	$(CI_WORKSPACE) --area github --stage validate

gate-github-security:
	$(CI_WORKSPACE) --area github --stage security

gate-github-test:
	$(CI_WORKSPACE) --area github --stage test

gate-github-build:
	$(CI_WORKSPACE) --area github --stage build

gate-scripts-lint:
	$(CI_WORKSPACE) --area scripts --stage lint

gate-scripts-validate:
	$(CI_WORKSPACE) --area scripts --stage validate

gate-scripts-security:
	$(CI_WORKSPACE) --area scripts --stage security

gate-scripts-test:
	$(CI_WORKSPACE) --area scripts --stage test

gate-scripts-build:
	$(CI_WORKSPACE) --area scripts --stage build

gate-workflows-lint: gate-github-lint

ci-local: ci-commitlint ci-python ci-docker ci-kubernetes ci-terraform ci-github ci-scripts ci-workflows
ci-quality: ci-python ci-docker ci-kubernetes ci-terraform ci-github ci-scripts ci-workflows
