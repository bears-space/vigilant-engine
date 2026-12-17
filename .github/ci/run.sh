#!/usr/bin/env bash
# Run the script on stdin. Optional arguments are Docker flags followed by the image.
set -euo pipefail

if (( $# == 0 )); then
  version_file="$GITHUB_WORKSPACE/.python-version"
  if [[ ! -s "$version_file" ]]; then
    echo ".python-version file is missing or empty in the repository root" >&2
    exit 1
  fi
  python_version=$(<"$version_file")
  if [[ ! "$python_version" =~ ^([0-9]+\.[0-9]+)(\.[0-9]+)?$ ]]; then
    echo "Expected a Python version like X.Y or X.Y.Z in .python-version" >&2
    exit 1
  fi
  # Image tags use major.minor. Let uv honor an optional patch pin too.
  set -- -e "UV_PYTHON=$python_version" "ghcr.io/astral-sh/uv:python${BASH_REMATCH[1]}-bookworm"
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
