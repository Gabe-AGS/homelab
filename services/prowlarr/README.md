# Prowlarr

Manages the indexers in one place and syncs them to Radarr, Sonarr and Lidarr, so I don't configure them three times.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 9696 |

## Notes on the config

- Uses `1.1.1.1` and `8.8.8.8` as DNS instead of my Pi-hole.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
