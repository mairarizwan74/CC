#!/usr/bin/env bash
set -Eeuo pipefail

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="${PROJECT_ROOT}/app"
MANIFEST="${PROJECT_ROOT}/backups/manifest.sha256"

mkdir -p "${APP_DIR}" "${PROJECT_ROOT}/backups"

if [[ ! -f "${APP_DIR}/index.html" ]]; then
    cat > "${APP_DIR}/index.html" <<'HTML'
<!DOCTYPE html>
<html>
<head>
    <title>Project 9 - Disaster Recovery</title>
</head>
<body>
    <h1>Project 9 - Disaster Recovery</h1>
    <p>Application Version: 1.0</p>
    <p>Disaster recovery test application.</p>
</body>
</html>
HTML
fi

(
    cd "${APP_DIR}"
    sha256sum index.html > "${MANIFEST}"
)

echo "SHA-256 manifest created:"
cat "${MANIFEST}"
