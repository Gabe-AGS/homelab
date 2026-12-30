# Sonarr

Same idea as Radarr, but for series and anime.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 8989 |

## Notes on the config

- Two libraries: `minhasseries` (series) and `meusanimes` (anime).
- Shares `/mnt/storage/downloads` with qBittorrent.
- Reaches qBittorrent on the host through `host.docker.internal`.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
