#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
METRICS_FILE="${PROJECT_ROOT}/backups/recovery-metrics.log"

START_EPOCH="$(date +%s)"
START_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

mkdir -p "$(dirname "${METRICS_FILE}")"

phase_start() {
    PHASE_NAME="$1"
    PHASE_EPOCH="$(date +%s)"
    PHASE_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo
    echo "========== ${PHASE_NAME}: START =========="
    echo "Start UTC: ${PHASE_UTC}"
}

phase_end() {
    local end_epoch end_utc duration

    end_epoch="$(date +%s)"
    end_utc="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    duration="$((end_epoch - PHASE_EPOCH))"

    {
        echo "${PHASE_NAME} start UTC: ${PHASE_UTC}"
        echo "${PHASE_NAME} end UTC: ${end_utc}"
        echo "${PHASE_NAME} duration seconds: ${duration}"
    } >> "${METRICS_FILE}"

    echo "${PHASE_NAME}: SUCCESS"
    echo "End UTC: ${end_utc}"
    echo "Duration: ${duration} seconds"
}

echo "========== PROJECT 9 RESTORE =========="
echo "Restore started: ${START_UTC}"

if [[ $# -ne 1 ]]; then
    echo "ERROR: Supply an explicit backup archive filename."
    echo "Usage: ./scripts/restore.sh project9-backup-TIMESTAMP.tar.gz"
    exit 1
fi

ARCHIVE_NAME="$1"

if [[ ! "${ARCHIVE_NAME}" =~ ^project9-backup-[0-9]{8}T[0-9]{6}Z\.tar\.gz$ ]]; then
    echo "ERROR: Invalid backup archive filename."
    exit 1
fi

BUCKET_NAME="$(terraform -chdir="${TERRAFORM_DIR}" output -raw backup_bucket_name)"

if [[ -z "${BUCKET_NAME}" ]]; then
    echo "ERROR: S3 bucket name unavailable."
    exit 1
fi

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT

ARCHIVE="${TEMP_DIR}/${ARCHIVE_NAME}"
CHECKSUM="${TEMP_DIR}/${ARCHIVE_NAME}.sha256"
STAGING="${TEMP_DIR}/extracted"

phase_start "S3 backup download"

aws s3 cp \
    "s3://${BUCKET_NAME}/project9-backups/${ARCHIVE_NAME}" \
    "${ARCHIVE}"

aws s3 cp \
    "s3://${BUCKET_NAME}/project9-backups/${ARCHIVE_NAME}.sha256" \
    "${CHECKSUM}"

phase_end "S3 backup download"

phase_start "Archive checksum validation"

(
    cd "${TEMP_DIR}"
    sha256sum --check "${ARCHIVE_NAME}.sha256"
)

phase_end "Archive checksum validation"

phase_start "Backup extraction"

mkdir -p "${STAGING}"
tar -xzf "${ARCHIVE}" -C "${STAGING}"

if [[ ! -f "${STAGING}/app/index.html" || ! -f "${STAGING}/backups/manifest.sha256" ]]; then
    echo "ERROR: Application or manifest missing from archive."
    exit 1
fi

phase_end "Backup extraction"

phase_start "Application integrity validation"

(
    cd "${STAGING}/app"
    sha256sum --check "${STAGING}/backups/manifest.sha256"
)

phase_end "Application integrity validation"

phase_start "Local application restoration"

install -D -m 0644 \
    "${STAGING}/app/index.html" \
    "${PROJECT_ROOT}/app/index.html"

install -D -m 0644 \
    "${STAGING}/backups/manifest.sha256" \
    "${PROJECT_ROOT}/backups/manifest.sha256"

(
    cd "${PROJECT_ROOT}/app"
    sha256sum --check "${PROJECT_ROOT}/backups/manifest.sha256"
)

phase_end "Local application restoration"

phase_start "Ansible inventory generation"

"${PROJECT_ROOT}/scripts/generate-inventory.sh"

phase_end "Ansible inventory generation"

phase_start "Ansible server configuration"

ANSIBLE_CONFIG="${PROJECT_ROOT}/ansible/ansible.cfg" \
ansible-playbook \
    -i "${PROJECT_ROOT}/ansible/inventory.ini" \
    "${PROJECT_ROOT}/ansible/playbooks/site.yml"

phase_end "Ansible server configuration"

END_EPOCH="$(date +%s)"
END_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
DURATION="$((END_EPOCH - START_EPOCH))"

{
    echo "Restore archive: ${ARCHIVE_NAME}"
    RECOVERY_POINT="${ARCHIVE_NAME#project9-backup-}"
RECOVERY_POINT="${RECOVERY_POINT%.tar.gz}"
echo "Restore recovery point UTC: ${RECOVERY_POINT}"
    echo "Restore start UTC: ${START_UTC}"
    echo "Restore end UTC: ${END_UTC}"
    echo "Restore duration seconds: ${DURATION}"
    echo "Restore status: SUCCESS"
    echo "----------------------------------------"
} >> "${METRICS_FILE}"

echo
echo "========== RESTORE COMPLETE =========="
echo "Archive: ${ARCHIVE_NAME}"
echo "Restore ended: ${END_UTC}"
echo "Total duration: ${DURATION} seconds"
echo "Confirmation: RESTORE SUCCESSFUL"
