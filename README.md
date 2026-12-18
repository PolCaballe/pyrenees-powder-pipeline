# Pyrenees Powder Pipeline

Event-driven snow forecast and **Powder Score (0–100)** pipeline for **8 major Pyrenees ski resorts**, built with **Python 3.12**, **OpenTofu**, **FastAPI**, and an **Always Free / $0/month** AWS architecture backed by the official [`aws/aws-emulator`](https://github.com/aws/aws-emulator) for zero-cost local & CI parity.

> **Project Status:** Milestone 1 (Foundation, Official AWS Emulator & Local OpenTofu Infrastructure). See [ROADMAP.md](ROADMAP.md) for the full delivery plan across all milestones.

---

## Architecture

```mermaid
flowchart LR
    Cron["EventBridge Schedule (prod) / CLI (local)"] --> Ingest["Ingestor (Python + httpx + boto3)"]
    OpenMeteo["Open-Meteo Forecast API"] --> Ingest
    Ingest -->|"Partitioned raw JSON"| S3["Amazon S3 (raw)"]
    Ingest -->|"Compact event"| SQS["Amazon SQS"]
    SQS -->|"After N failures"| DLQ["Amazon SQS DLQ"]
    SQS --> Proc["Processor (Powder Score)"]
    S3 --> Proc
    Proc -->|"Latest + history + TTL"| DDB["Amazon DynamoDB"]
    Proc -->|"Score >= threshold (dedup)"| SNS["Amazon SNS Alerts"]
    DDB --> API["FastAPI Service (Docker / Lambda)"]
```

---

## Tech Stack

| Layer | Technology | Purpose |
| :--- | :--- | :--- |
| **IaC** | **OpenTofu** (`>= 1.9`) | Modular AWS provisioning (`storage`, `messaging`, `compute`, `guardrails`) across `local` & `prod` |
| **Local AWS** | **Official `aws/aws-emulator`** | In-memory AWS API parity with HTTPS + SigV4 signing (no AWS account needed locally/CI) |
| **Backend / Workers** | **Python 3.12**, **Pydantic v2**, **httpx**, **boto3** | Hexagonal domain/adapter pipeline & explainable Powder Score engine |
| **API** | **FastAPI** + **Uvicorn** | REST API serving resort rankings, forecasts, history, and metrics |
| **Storage & Messaging** | **S3**, **DynamoDB**, **SQS + DLQ**, **SNS** | Partitioned raw data lake, single-table forecasts with TTL, resilient async queue, alerting |
| **Tooling & CI/CD** | **`uv`**, **`ruff`**, **`mypy`**, **`pytest`**, **GitHub Actions** | Fast dependency locking, strict typing, linting, IaC checks (`tflint`/`checkov`), E2E CI |

---

## Quickstart (Local AWS Emulator + OpenTofu)

### Prerequisites
- Docker Engine & Docker Compose v2
- OpenTofu (`>= 1.9`)
- AWS CLI v2
- `uv` (`>= 0.5`)

### 1. Start the Official AWS Emulator
Builds the emulator image from AWS's official Amazon Linux 2023 RPM package, starts it on `https://127.0.0.1:9297`, and waits for the healthcheck + ephemeral TLS/SigV4 credentials in `.local/aws-emulator/9297/`:

```bash
make up
```

### 2. Provision Local AWS Infrastructure with OpenTofu
Initializes OpenTofu and applies the `storage` (S3 + DynamoDB) and `messaging` (SQS + DLQ + SNS) modules against the local emulator:

```bash
make infra-init
make infra-apply
```

### 3. Verify Resources in the Emulator
Inspects provisioned resources using AWS CLI v2 over HTTPS + SigV4:

```bash
make infra-verify
```

### 4. Tear Down
Stops the emulator container and removes ephemeral local state (since `aws-emulator` stores state in memory):

```bash
make down
```

---

## Key Engineering Highlights

- **True Local/CI Parity (`aws/aws-emulator`):** Builds directly from AWS's official `.rpm` release without third-party community image dependencies. Local tools and OpenTofu authenticate using the emulator's generated self-signed `ca.pem` (`AWS_CA_BUNDLE`) and temporary SigV4 credentials (`AWS_SHARED_CREDENTIALS_FILE`).
- **Modular OpenTofu Design:** Reusable modules under `infra/modules/` enforce encryption at rest, S3 public access blocks, lifecycle expiration, SQS Dead-Letter Queue redrive policies, and DynamoDB TTLs across both `local` and `prod`.
- **Designed for $0/month Production Cost:** Uses AWS Always Free tier primitives only (Lambda, SQS, DynamoDB `PAY_PER_REQUEST`, SNS, EventBridge Scheduler) plus a dedicated `$1.00` AWS Budget guardrail module.

---

## Repository Layout

```text
pyrenees-powder-pipeline/
├── config/
│   └── resorts.yaml              # 8 Pyrenees ski resorts (coordinates & elevations)
├── docker/
│   └── aws-emulator/             # Official AWS Emulator Dockerfile (AL2023 + official RPM)
├── infra/
│   ├── modules/
│   │   ├── storage/              # S3 raw bucket + DynamoDB forecasts table
│   │   └── messaging/            # SQS queue, DLQ redrive policy, SNS alerts topic
│   └── envs/
│       └── local/                # Local OpenTofu environment targeting aws-emulator
├── scripts/
│   ├── emulator-env.sh           # Exports AWS_* env vars for CLI / OpenTofu / Python
│   └── wait-emulator.sh          # Polls emulator HTTPS healthcheck & credential readiness
├── src/pyrenees_powder/          # Python package (domain, adapters, services, entrypoints)
├── docker-compose.yml
├── Makefile
├── pyproject.toml
└── ROADMAP.md
```
