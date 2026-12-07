#!/usr/bin/env bash
# Доставка статического ресурса на devops-vm
# Использование: scripts/deploy.sh [--dry-run]
set -euo pipefail

REMOTE="devops"
REMOTE_DIR="/var/www/devops-site"
SITE_URL="https://devops.local"
CA_CERT="${HOME}/devops.crt"
ROOT="$(git rev-parse --show-toplevel)"
LOCAL_DIR="${ROOT}/site/"
DRY_RUN=0

if [[ "${1:-}" == "--dry-run" ]]; then
    DRY_RUN=1
elif [[ $# -gt 0 ]]; then
    echo "Использование: $0 [--dry-run]" >&2
    exit 1
fi

if [[ ! -f "${LOCAL_DIR}/index.html" ]]; then
    echo "Ошибка: не найден ${LOCAL_DIR}/index.html" >&2
    exit 1
fi

if [[ -n "$(git -C "${ROOT}" status --porcelain)" ]]; then
    echo "Ошибка: в репозитории есть незафиксированные изменения" >&2
    exit 1
fi

RSYNC=(rsync -az --delete --chmod=D755,F644 -e "ssh -o BatchMode=yes -o ConnectTimeout=5")

if [[ ${DRY_RUN} -eq 1 ]]; then
    "${RSYNC[@]}" --dry-run -v "${LOCAL_DIR}" "${REMOTE}:${REMOTE_DIR}/"
    exit 0
fi

"${RSYNC[@]}" -v "${LOCAL_DIR}" "${REMOTE}:${REMOTE_DIR}/"

if ! curl --fail --silent --show-error --cacert "${CA_CERT}" "${SITE_URL}" >/dev/null; then
    echo "Ошибка: ресурс ${SITE_URL} недоступен" >&2
    exit 1
fi

git -C "${ROOT}" rev-parse --short HEAD
