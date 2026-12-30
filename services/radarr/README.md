# Radarr

Keeps the movie library organized: finds releases, sends them to qBittorrent, then renames and moves the finished files.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 7878 |

## Notes on the config

- Uses the same `/mnt/storage/downloads` folder as qBittorrent, so finished downloads get picked up automatically.
- Config lives in `/var/lib/radarr` on the SSD, the movies on the HDD pool.
- `host.docker.internal` lets it reach qBittorrent, which runs directly on the host, not in Docker.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
