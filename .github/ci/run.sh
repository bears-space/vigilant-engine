#!/usr/bin/env bash
# Run the script on stdin. Optional arguments are Docker flags followed by the image.
set -euo pipefail

if (( $# == 0 )); then
  set -- ghcr.io/astral-sh/uv:python3.13-bookworm
fi

# Keep the checkout read-only. Each container owns its build tree, HOME and caches.
exec docker run --rm --init -i \
  --user "$(id -u):$(id -g)" \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --pids-limit=2048 \
  -e CI=true \
  -e HOME=/tmp \
  -v "${GITHUB_WORKSPACE}:/source:ro" \
  "$@" bash -euo pipefail -c '
    cp -R /source /tmp/workspace
    cd /tmp/workspace
    cat > /tmp/ci-step.sh
    exec bash -euo pipefail /tmp/ci-step.sh
  '
