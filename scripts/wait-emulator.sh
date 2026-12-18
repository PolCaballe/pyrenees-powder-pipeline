#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
PORT_DIR="${REPO_ROOT}/.local/aws-emulator/9297"
CA_FILE="${PORT_DIR}/ca.pem"
CREDS_FILE="${PORT_DIR}/emulator_credentials"
HEALTH_URL="https://127.0.0.1:9297/__admin/health"

mkdir -p "${REPO_ROOT}/.local/aws-emulator"

echo "Waiting for AWS Emulator at ${HEALTH_URL}..."
for i in $(seq 1 45); do
  if [[ -f "${CA_FILE}" && -f "${CREDS_FILE}" ]]; then
    if curl -sf --cacert "${CA_FILE}" "${HEALTH_URL}" >/dev/null 2>&1; then
      echo "AWS Emulator is ready (after ${i}s)."
      exit 0
    fi
  fi
  sleep 1
done

echo "ERROR: Timed out waiting for AWS Emulator after 45s." >&2
exit 1
