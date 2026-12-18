#!/usr/bin/env bash
# Source this script to configure AWS CLI v2, OpenTofu, and boto3 against the local AWS Emulator.

_EMU_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
_EMU_REPO_ROOT="$(cd "${_EMU_SCRIPT_DIR}/.." && pwd)"
_EMU_PORT_DIR="${_EMU_REPO_ROOT}/.local/aws-emulator/9297"

if [[ ! -f "${_EMU_PORT_DIR}/ca.pem" || ! -f "${_EMU_PORT_DIR}/emulator_credentials" ]]; then
  echo "ERROR: AWS Emulator files not found in ${_EMU_PORT_DIR}. Run 'make up' first." >&2
  return 1 2>/dev/null || exit 1
fi

export AWS_ENDPOINT_URL="https://127.0.0.1:9297"
export AWS_SHARED_CREDENTIALS_FILE="${_EMU_PORT_DIR}/emulator_credentials"
export AWS_CONFIG_FILE="${_EMU_PORT_DIR}/config"
export AWS_CA_BUNDLE="${_EMU_PORT_DIR}/ca.pem"
export AWS_EC2_METADATA_DISABLED="true"
export AWS_DISABLE_HOST_PREFIX_INJECTION="true"
export AWS_REGION="eu-west-1"
export AWS_DEFAULT_REGION="eu-west-1"

unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
