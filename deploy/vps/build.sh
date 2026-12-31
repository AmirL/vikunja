#!/bin/bash
# Builds vikunja-custom:main-<sha> on the VPS from a commit of this repo (default origin/main).
# Run on the Mac: deploy/vps/build.sh [commit]
# Go modules are vendored here, because downloads inside docker build on the VPS break.
set -euo pipefail
command -v go > /dev/null || { echo "Go is needed on this machine to vendor the modules: brew install go" >&2; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
repo=$(git -C "$here" rev-parse --show-toplevel)
commit=$(git -C "$repo" rev-parse "${1:-origin/main}")
version=main-${commit:0:8}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

mkdir "$work/src"
git -C "$repo" archive "$commit" | tar -x -C "$work/src"
(cd "$work/src" && go mod vendor)
cp "$here/Dockerfile" "$work/src/Dockerfile.vps"
tar -czf "$work/src.tgz" -C "$work/src" .
# One connection for both steps, so root login asks for one Duo push. VPS_SOCKET reuses an open one.
ssh_opts=(-o ControlMaster=auto -o "ControlPath=${VPS_SOCKET:-$work/ssh}" -o ControlPersist=60)
scp -q "${ssh_opts[@]}" "$work/src.tgz" vps-root:/root/vikunja-src.tgz
ssh "${ssh_opts[@]}" vps-root bash -s -- "$version" < "$here/vps-side.sh"
echo "built vikunja-custom:$version"
