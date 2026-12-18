SHELL := /usr/bin/env bash
export PATH := $(HOME)/.local/bin:$(PATH)

LOCAL_INFRA_DIR := infra/envs/local

.PHONY: help up down logs infra-init infra-plan infra-apply infra-destroy infra-verify fmt lint

help: ## Show available targets
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

up: ## Build and start the official AWS Emulator locally
	@mkdir -p .local/aws-emulator
	@LOCAL_UID=$$(id -u) LOCAL_GID=$$(id -g) docker compose up -d --build
	@./scripts/wait-emulator.sh

down: ## Stop the AWS Emulator and remove ephemeral local OpenTofu state
	@docker compose down
	@rm -f $(LOCAL_INFRA_DIR)/terraform.tfstate $(LOCAL_INFRA_DIR)/terraform.tfstate.backup

logs: ## Follow AWS Emulator container logs
	@docker compose logs -f aws-emulator

infra-init: ## Initialize OpenTofu providers for the local environment
	@tofu -chdir=$(LOCAL_INFRA_DIR) init -upgrade=false

infra-plan: ## Plan local infrastructure changes against the AWS Emulator
	@set -euo pipefail; source ./scripts/emulator-env.sh && tofu -chdir=$(LOCAL_INFRA_DIR) plan -detailed-exitcode

infra-apply: ## Apply local infrastructure to the AWS Emulator
	@set -euo pipefail; source ./scripts/emulator-env.sh && tofu -chdir=$(LOCAL_INFRA_DIR) apply -auto-approve

infra-destroy: ## Destroy local infrastructure in the AWS Emulator
	@set -euo pipefail; source ./scripts/emulator-env.sh && tofu -chdir=$(LOCAL_INFRA_DIR) destroy -auto-approve

infra-verify: ## Inspect provisioned local AWS resources via AWS CLI v2
	@set -euo pipefail; source ./scripts/emulator-env.sh && \
	echo "=== S3 Buckets ===" && aws s3 ls && \
	echo "=== DynamoDB Tables ===" && aws dynamodb list-tables && \
	echo "=== SQS Queues ===" && aws sqs list-queues && \
	echo "=== SNS Topics ===" && aws sns list-topics

fmt: ## Format OpenTofu and Python files
	@tofu fmt -recursive infra
	@uv run ruff format src

lint: ## Run formatting, OpenTofu validation, and Python static checks
	@tofu fmt -check -recursive infra
	@tofu -chdir=$(LOCAL_INFRA_DIR) validate
	@uv run ruff check src
