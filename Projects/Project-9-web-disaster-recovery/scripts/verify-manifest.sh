#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "Verifying application integrity..."

(
    cd "${PROJECT_ROOT}/app"
    sha256sum --check ../backups/manifest.sha256
)

echo "Application integrity verification passed."
