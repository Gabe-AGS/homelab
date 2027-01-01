#!/bin/bash
# Validates every docker-compose.yml in services/ with `docker compose config`.
# Runs in GitHub Actions on every push, and can be run locally the same way.
#
# The repo uses placeholders instead of real values (TAILSCALE_IP, .env.example),
# so each project is copied to a temp folder and the placeholders are filled in
# with harmless test values before validating.
set -uo pipefail

COMPOSE=${COMPOSE:-docker compose}
TEST_IP=100.64.0.1      # any valid Tailscale-range address works for validation
failed=()

for file in services/*/docker-compose.yml; do
  name=$(basename "$(dirname "$file")")
  tmp=$(mktemp -d)
  cp -R "services/$name/." "$tmp/"
  sed -i "s/TAILSCALE_IP/$TEST_IP/g" "$tmp/docker-compose.yml"
  [ -f "$tmp/.env.example" ] && cp "$tmp/.env.example" "$tmp/.env"
  if output=$(cd "$tmp" && $COMPOSE config -q 2>&1); then
    echo "ok    $name"
  else
    echo "FAIL  $name"; printf '      %s\n' "${output//$'\n'/$'\n'      }"
    failed+=("$name")
  fi
  rm -rf "$tmp"
done

if [ ${#failed[@]} -gt 0 ]; then
  echo; echo "Invalid compose files: ${failed[*]}"; exit 1
fi
echo; echo "All compose files are valid."
