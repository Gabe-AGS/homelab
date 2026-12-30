# Lidarr

Same idea as Radarr, for music. The music folder is also what Navidrome and Jellyfin play from.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 8686 |

## Notes on the config

- Music goes to `/mnt/storage/media/music`, which Navidrome, Jellyfin and Aurral also read.
- Shares `/mnt/storage/downloads` with qBittorrent.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
