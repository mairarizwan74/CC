#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TERRAFORM_DIR="${PROJECT_ROOT}/terraform"
BACKUP_DIR="${PROJECT_ROOT}/backups/archives"
METRICS_FILE="${PROJECT_ROOT}/backups/recovery-metrics.log"

mkdir -p "${BACKUP_DIR}"

START_EPOCH="$(date +%s)"
START_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

phase_start() {
    PHASE_EPOCH="$(date +%s)"
    PHASE_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    echo
    echo "========== $1: START =========="
    echo "Start UTC: ${PHASE_UTC}"
}

phase_end() {
    local name="$1"
    local end_epoch end_utc

    end_epoch="$(date +%s)"
    end_utc="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

    {
        echo "${name} start UTC: ${PHASE_UTC}"
        echo "${name} end UTC: ${end_utc}"
        echo "${name} duration seconds: $((end_epoch - PHASE_EPOCH))"
    } >> "${METRICS_FILE}"

    echo "${name}: SUCCESS"
    echo "End UTC: ${end_utc}"
    echo "Duration: $((end_epoch - PHASE_EPOCH)) seconds"
}

echo "========== PROJECT 9 BACKUP =========="
echo "Backup started: ${START_UTC}"

BUCKET_NAME="$(terraform -chdir="${TERRAFORM_DIR}" output -raw backup_bucket_name)"

if [[ -z "${BUCKET_NAME}" ]]; then
    echo "ERROR: S3 backup bucket not found."
    exit 1
fi

for path in app/index.html ansible/ansible.cfg ansible/inventory.ini.example ansible/playbooks ansible/roles scripts docs/runbook.md backups/manifest.sha256; do
    if [[ ! -e "${PROJECT_ROOT}/${path}" ]]; then
        echo "ERROR: Required backup path missing: ${path}"
        exit 1
    fi
done

echo "S3 Bucket: ${BUCKET_NAME}"

phase_start "Application integrity check"
(
    cd "${PROJECT_ROOT}/app"
    sha256sum --check "${PROJECT_ROOT}/backups/manifest.sha256"
)
phase_end "Application integrity check"

TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
ARCHIVE_NAME="project9-backup-${TIMESTAMP}.tar.gz"
ARCHIVE="${BACKUP_DIR}/${ARCHIVE_NAME}"
CHECKSUM_NAME="${ARCHIVE_NAME}.sha256"
CHECKSUM="${BACKUP_DIR}/${CHECKSUM_NAME}"

phase_start "Archive creation"
tar -czf "${ARCHIVE}" \
    -C "${PROJECT_ROOT}" \
    app \
    ansible/ansible.cfg \
    ansible/inventory.ini.example \
    ansible/playbooks \
    ansible/roles \
    scripts \
    docs/runbook.md \
    backups/manifest.sha256
phase_end "Archive creation"

phase_start "Archive checksum generation"
(
    cd "${BACKUP_DIR}"
    sha256sum "${ARCHIVE_NAME}" > "${CHECKSUM_NAME}"
)
phase_end "Archive checksum generation"

phase_start "S3 upload"
aws s3 cp "${ARCHIVE}" \
    "s3://${BUCKET_NAME}/project9-backups/${ARCHIVE_NAME}" \
    --sse AES256

aws s3 cp "${CHECKSUM}" \
    "s3://${BUCKET_NAME}/project9-backups/${CHECKSUM_NAME}" \
    --sse AES256
phase_end "S3 upload"

TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TEMP_DIR}"' EXIT

phase_start "S3 backup integrity verification"
aws s3 cp \
    "s3://${BUCKET_NAME}/project9-backups/${ARCHIVE_NAME}" \
    "${TEMP_DIR}/${ARCHIVE_NAME}"

LOCAL_HASH="$(sha256sum "${ARCHIVE}" | awk '{print $1}')"
S3_HASH="$(sha256sum "${TEMP_DIR}/${ARCHIVE_NAME}" | awk '{print $1}')"

echo "Local SHA-256: ${LOCAL_HASH}"
echo "S3 SHA-256:    ${S3_HASH}"

if [[ "${LOCAL_HASH}" != "${S3_HASH}" ]]; then
    echo "ERROR: S3 backup integrity verification failed."
    exit 1
fi

aws s3 ls "s3://${BUCKET_NAME}/project9-backups/${ARCHIVE_NAME}"
aws s3 ls "s3://${BUCKET_NAME}/project9-backups/${CHECKSUM_NAME}"
phase_end "S3 backup integrity verification"

END_EPOCH="$(date +%s)"
END_UTC="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
DURATION="$((END_EPOCH - START_EPOCH))"

{
    echo "Backup archive: ${ARCHIVE_NAME}"
    echo "Backup start UTC: ${START_UTC}"
    echo "Backup end UTC: ${END_UTC}"
    echo "Backup duration seconds: ${DURATION}"
    echo "Backup recovery point UTC: ${TIMESTAMP}"
    echo "Backup status: SUCCESS"
    echo "----------------------------------------"
} >> "${METRICS_FILE}"

echo
echo "========== BACKUP COMPLETE =========="
echo "Archive: ${ARCHIVE_NAME}"
echo "Recovery point UTC: ${TIMESTAMP}"
echo "Local location: ${BACKUP_DIR}"
echo "S3 location: s3://${BUCKET_NAME}/project9-backups/"
echo "Total duration: ${DURATION} seconds"
echo "Confirmation: BACKUP SUCCESSFUL"
