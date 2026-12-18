# Pyrenees Powder Pipeline — Engineering Roadmap

## Project Goal & Zero-Cost Cloud Philosophy

`pyrenees-powder-pipeline` is an event-driven data and cloud infrastructure project that tracks snow conditions across **8 major Pyrenees ski resorts**, computes an explainable **Powder Score (0–100)**, and dispatches alerts when powder conditions exceed configurable thresholds.

Every engineering decision prioritizes **production realism at $0/month cost**:
- **Local & CI parity without AWS charges:** Uses the official [`aws/aws-emulator`](https://github.com/aws/aws-emulator) built from AWS's official Linux package in Docker, preserving real HTTPS + SigV4 signing behavior.
- **Modular Infrastructure as Code:** Built with **OpenTofu** using reusable modules (`storage`, `messaging`, `compute`, `guardrails`) shared across `local` and `prod` environments.
- **Always Free Cloud Footprint (`prod`):** Serverless compute (AWS Lambda + EventBridge Scheduler), `PAY_PER_REQUEST` DynamoDB with 90-day TTL, S3 lifecycle expiration, SQS + DLQ, SNS notifications, and an explicit **$1 AWS Budget guardrail** (alerts at 50% and 80% forecast/actual spend). No NAT Gateways, EC2 instances, or RDS databases.
- **Zero-trust CI/CD:** GitHub Actions static analysis, IaC security scanning (`tflint`, `checkov`), full E2E integration tests against the emulator on every PR, and keyless AWS deployment via **GitHub OIDC**.

---

## Phase 0 — Ubuntu DevOps Toolchain Setup

- [x] Install Docker Engine, Docker Compose v2, and Buildx (with non-root `docker` group membership)
- [x] Install OpenTofu (`v1.13.x`)
- [x] Install AWS CLI v2
- [x] Install `uv` and pin Python `3.12` for Lambda runtime compatibility
- [x] Verify CLI versions and non-root Docker daemon access

**Definition of Done:** `docker compose version`, `tofu version`, `aws --version`, and `uv --version` succeed and `docker info` runs without `sudo`.

---

## Milestone 1 — Repository Foundation, AWS Emulator & Local IaC

- [x] Initialize independent Git repository with `pyproject.toml`, `.gitignore`, and Python `3.12` virtual environment (`uv sync`)
- [x] Create `config/resorts.yaml` cataloging 8 Pyrenees ski resorts with coordinates and base/mid/summit elevations
- [x] Build `docker/aws-emulator/Dockerfile` from the official Amazon Linux 2023 image and AWS Emulator `.rpm` package
- [x] Configure `docker-compose.yml`, `scripts/wait-emulator.sh`, and `scripts/emulator-env.sh` with proper UID mapping, HTTPS CA bundle, and SigV4 credentials
- [x] Implement reusable OpenTofu `storage` module (S3 bucket with public access block, versioning, SSE-AES256, lifecycle rules + DynamoDB table with TTL)
- [x] Implement reusable OpenTofu `messaging` module (SQS ingestion queue, SQS Dead-Letter Queue with redrive policy, SNS alerts topic)
- [x] Wire `infra/envs/local` and `Makefile` automation (`up`, `down`, `infra-init`, `infra-plan`, `infra-apply`, `infra-verify`, `lint`)

**Definition of Done:** `make up && make infra-apply` provisions S3, DynamoDB, SQS, DLQ, and SNS in the local AWS Emulator; a follow-up `tofu plan -detailed-exitcode` returns `0` (idempotent); `make infra-verify` and CLI smoke tests confirm all 4 services operate over HTTPS + SigV4.

---

## Milestone 2 — Domain Logic, Open-Meteo Ingestor & SQS/DLQ Processor

- [ ] Implement Pydantic v2 domain models for resorts, raw hourly forecasts, and scored snapshots (`src/pyrenees_powder/domain/models.py`)
- [ ] Implement explainable **Powder Score (0–100)** engine (`src/pyrenees_powder/domain/scoring.py`) weighting:
  - 24h & 72h forecasted `snowfall`
  - Ground `snow_depth` base
  - Snow quality (comparing `freezing_level_height` against resort base/mid/summit elevations)
  - Wind penalty (`wind_speed_10m` lift-closure risk)
- [ ] Build Open-Meteo Forecast API client (`httpx` with retries/backoff) and pure `boto3` adapters (`S3`, `SQS`, `DynamoDB`, `SNS`) configured solely via standard AWS environment variables
- [ ] Implement `ingest` service (Open-Meteo -> partitioned JSON in S3 -> compact SQS event)
- [ ] Implement `process` service (SQS batch poll -> fetch S3 payload -> score -> DynamoDB `LATEST` + historical records with TTL -> SNS alert with deduplication)
- [ ] Add unit test suite (`tests/unit`) covering scoring edge cases, Open-Meteo parsing (`respx` mocks), and alert deduplication

**Definition of Done:** `uv run pytest tests/unit` passes at 100%, `uv run mypy src` passes in strict mode, and running `ingest` + `process` locally against Open-Meteo and the AWS Emulator persists real Pyrenees powder scores in DynamoDB.

---

## Milestone 3 — Containerized FastAPI Service & E2E Integration Tests

- [ ] Build `FastAPI` service (`src/pyrenees_powder/entrypoints/api.py`) exposing:
  - `GET /health`
  - `GET /ranking` (sorted Pyrenees resorts by Powder Score)
  - `GET /resorts`
  - `GET /resorts/{slug}/forecast`
  - `GET /resorts/{slug}/history`
  - `GET /metrics`
- [ ] Create multi-stage non-root `docker/app/Dockerfile` (Python 3.12 + `uv`)
- [ ] Add API & worker containers to `docker-compose.yml` using `network_mode: "service:aws-emulator"` to preserve loopback SAN TLS verification
- [ ] Implement end-to-end integration test suite (`tests/integration`) against live `aws-emulator`:
  - Full `ingest -> S3 -> SQS -> process -> DynamoDB -> FastAPI` flow
  - Poison-message test verifying redrive into SQS DLQ after `maxReceiveCount` failures
  - Threshold breach test verifying SNS alert publication and deduplication

**Definition of Done:** `make test-e2e` passes end-to-end without any AWS account, and `curl http://127.0.0.1:8000/ranking` returns live ranked Pyrenees resorts.

---

## Milestone 4 — GitHub Actions CI/CD & IaC Security Scanning

- [ ] Add `.github/workflows/ci.yml` running on every push and pull request:
  - Python quality gate: `ruff check`, `ruff format --check`, `mypy src`, `pytest tests/unit`
  - IaC quality & security gate: `tofu fmt -check -recursive`, `tofu validate`, `tflint`, `checkov`
  - Containerized E2E gate: build/start `aws-emulator`, apply `infra/envs/local`, run `pytest tests/integration`
- [ ] Resolve any `tflint` or `checkov` findings cleanly (with documented justifications for local-only overrides)

**Definition of Done:** All CI jobs pass cleanly in GitHub Actions with zero static-analysis or high/critical IaC security findings.

---

## Milestone 5 — Production AWS Deployment (`Always Free` + OIDC + Budget Guardrail)

- [ ] Implement OpenTofu `compute` module (Lambda functions for ingestor, processor, and optional FastAPI via Mangum, EventBridge Scheduler cron, least-privilege IAM roles)
- [ ] Implement OpenTofu `guardrails` module (`aws_budgets_budget` $1/month limit with 50% and 80% notifications + 7-day CloudWatch log retention)
- [ ] Wire `infra/envs/prod` with S3 remote backend using OpenTofu native state locking (`use_lockfile = true`)
- [ ] Configure `.github/workflows/cd-prod.yml` using **GitHub OIDC** federation (zero long-lived AWS access keys)
- [ ] Deploy to AWS (`eu-south-2` or `eu-west-1`), verify scheduled runs, confirm email SNS alert delivery, and confirm $0.00 billing

**Definition of Done:** Production stack runs autonomously on AWS Always Free tier with active $1 budget guardrails and verified SNS notifications.

---

## Milestone 6 — Portfolio Polish & Documentation

- [ ] Document Architecture Decision Records (ADRs): AWS Emulator vs LocalStack, S3 native state locking, serverless vs always-on EC2, Powder Score formula
- [ ] Add real API sample responses, terminal demo output, and verified AWS Cost Explorer breakdown ($0.00/mo)
- [ ] Verify fresh-clone developer experience (`make up && make demo` completes in under 2 minutes)

**Definition of Done:** Repository is ready to share with engineering recruiters and hiring managers, with a reproducible one-command local demo.
