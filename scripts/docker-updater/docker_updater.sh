#!/bin/bash
# =============================================================================
# docker_updater.sh: updates every Docker Compose project on the server
#
# For each project: pull the new images, then recreate only the containers
# whose image changed. Runs from the "Docker updater" button on my Glance
# dashboard (through docker-updater-api.py), or by hand.
#
# - Keeps going if one project fails, and lists the failures at the end
#   (exit code 1 if anything failed).
# - Projects in PULL_ONLY only download the new image. Minecraft is started
#   on demand, so `up -d` here would turn it on.
# - Warns about compose projects in /opt/docker that aren't in either list,
#   so a new service doesn't get forgotten.
# =============================================================================
set -uo pipefail

BASE="${DOCKER_BASE:-/opt/docker}"

PROJECTS=(
  immich mealie aurral glance bentopdf searxng
  prowlarr radarr sonarr lidarr jellyfin
  vaultwarden nextcloud copyparty filebrowser listmonk
  wordpress wordpress2 site
  cloudflared playit
)
PULL_ONLY=(minecraft)
IGNORE=(odysseus)   # not updated by this script on purpose

FAILED=()
log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }

update() {
  local name=$1 mode=$2 dir="$BASE/$1"
  if [ ! -f "$dir/docker-compose.yml" ] && [ ! -f "$dir/compose.yml" ]; then
    log "SKIP  $name (no compose file in $dir)"
    return
  fi
  log "──── $name ────"
  if ! (cd "$dir" && docker compose pull --quiet); then
    log "FAIL  $name: pull failed"; FAILED+=("$name"); return
  fi
  if [ "$mode" = "pull-only" ]; then
    log "OK    $name (image downloaded, not started)"
    return
  fi
  if ! (cd "$dir" && docker compose up -d --remove-orphans); then
    log "FAIL  $name: up failed"; FAILED+=("$name"); return
  fi
  log "OK    $name"
}

log "=== Docker Updater ==="

for p in "${PROJECTS[@]}"; do update "$p" normal; done
for p in "${PULL_ONLY[@]}"; do update "$p" pull-only; done

# anything in /opt/docker that nobody told this script about?
known=" ${PROJECTS[*]} ${PULL_ONLY[*]} ${IGNORE[*]} "
for f in "$BASE"/*/docker-compose.yml "$BASE"/*/compose.yml; do
  [ -e "$f" ] || continue
  name=$(basename "$(dirname "$f")")
  [[ $name == *.removed ]] && continue
  [[ $known == *" $name "* ]] || log "WARN  $name is not in the update list"
done

log "=== Cleaning up old images ==="
docker image prune -f

echo
docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}"
echo

if [ ${#FAILED[@]} -gt 0 ]; then
  log "=== Done, with failures: ${FAILED[*]} ==="
  exit 1
fi
log "=== Update complete, no failures ==="
