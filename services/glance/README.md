# Glance

The dashboard in the main README screenshot: every service's status, DNS stats, disk usage, weather, and the Minecraft server.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 8585 → 8080 |

## Notes on the config

- `/` and `/mnt/storage` are mounted **read-only** so the server-stats widget can show SSD and HDD usage.
- The `monitor` widget pings every service. Containers that only listen on localhost are checked by container name over the shared `glance_default` Docker network.
- Custom widgets: Minecraft status (from my [control panel](https://github.com/Gabe-AGS/minecraft-control-panel)), Epic Games free games, Steam deals in R$.
- The Pi-hole password comes from `.env` (`${PIHOLE_PASSWORD}`), not the YAML.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
