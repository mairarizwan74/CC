#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
METRICS_FILE="${PROJECT_ROOT}/backups/recovery-metrics.log"

mkdir -p "$(dirname "${METRICS_FILE}")"

START_EPOCH="$(date +%s)"
START_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

record_phase() {
    echo "$1 | $2 | $3" >> "${METRICS_FILE}"
}

run_phase() {
    local phase="$1"
    shift

    local start_epoch
    local start_utc
    local end_epoch
    local end_utc

    start_epoch="$(date +%s)"
    start_utc="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    echo
    echo "========== ${phase}: START =========="
    echo "Start UTC: ${start_utc}"

    "$@"

    end_epoch="$(date +%s)"
    end_utc="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    record_phase "${phase}" "${start_utc}" "${end_utc}"
    echo "${phase} completed successfully."
    echo "End UTC: ${end_utc}"
    echo "Duration: $((end_epoch - start_epoch)) seconds"
}

echo "========== PROJECT 9 COMPUTE REBUILD =========="
echo "This operation recreates only the three EC2 instances."
echo "S3 bucket, network resources, key pair and Terraform state are preserved."

if [[ ! -f "${TERRAFORM_DIR}/terraform.tfstate" ]]; then
    echo "ERROR: Terraform state file not found."
    exit 1
fi

if [[ ! -x "${PROJECT_ROOT}/scripts/generate-inventory.sh" ]]; then
    echo "ERROR: Inventory generator is missing or not executable."
    exit 1
fi

echo
read -r -p "Type REBUILD to continue: " CONFIRMATION

if [[ "${CONFIRMATION}" != "REBUILD" ]]; then
    echo "Rebuild cancelled. No infrastructure changes made."
    exit 1
fi

run_phase "Terraform compute provisioning" \
    terraform -chdir="${TERRAFORM_DIR}" apply \
    -input=false \
    -auto-approve \
    -target=module.gateway.aws_instance.gateway \
    -target='module.backends.aws_instance.backend[0]' \
    -target='module.backends.aws_instance.backend[1]'

run_phase "Ansible inventory generation" \
    "${PROJECT_ROOT}/scripts/generate-inventory.sh"

run_phase "Ansible server configuration" \
    env ANSIBLE_CONFIG="${PROJECT_ROOT}/ansible/ansible.cfg" \
    ansible-playbook \
    -i "${PROJECT_ROOT}/ansible/inventory.ini" \
    "${PROJECT_ROOT}/ansible/playbooks/site.yml"

END_EPOCH="$(date +%s)"
END_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
DURATION="$((END_EPOCH - START_EPOCH))"

{
    echo "Rebuild start UTC: ${START_UTC}"
    echo "Rebuild end UTC: ${END_UTC}"
    echo "Rebuild duration seconds: ${DURATION}"
    echo "Rebuild status: SUCCESS"
    echo "----------------------------------------"
} >> "${METRICS_FILE}"

echo
echo "========== COMPUTE REBUILD COMPLETE =========="
echo "End UTC: ${END_UTC}"
echo "Total duration: ${DURATION} seconds"
echo "Status: SUCCESS"
