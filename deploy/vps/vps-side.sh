#!/bin/bash
# Runs on the VPS, fed by build.sh. Stops the build if free disk falls under 4G:
# a full disk takes Postgres, Redis and MinIO down with it.
set -u
version=$1
dir=$(mktemp -d /root/vikunja-build.XXXX)
tar -xzf /root/vikunja-src.tgz -C "$dir"
docker build -f "$dir/deploy/vps/Dockerfile" --build-arg RELEASE_VERSION="$version" -t "vikunja-custom:$version" "$dir" &
build=$!
while kill -0 "$build" 2>/dev/null; do
  free=$(df --output=avail -BG / | tail -1 | tr -dc 0-9)
  if [ "$free" -lt 4 ]; then
    echo "free disk ${free}G, stopping the build"
    kill "$build"
    break
  fi
  sleep 5
done
wait "$build"
status=$?
docker builder prune -af > /dev/null
rm -rf "$dir" /root/vikunja-src.tgz
echo "free disk after the build: $(df -h --output=avail / | tail -1)"
exit "$status"
