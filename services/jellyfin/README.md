# Jellyfin

My own Netflix: movies, series and anime from the HDD pool, streamed to the TV, phones and browsers.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) + Tailscale |
| **Port** | 8096 (host network) |

## Notes on the config

- Runs with `network_mode: host`, so it's on port 8096 directly and local discovery works.
- `/dev/dri/renderD128` is passed in for **hardware transcoding** on the Ryzen's Vega iGPU (VAAPI). Without it the 4-core CPU struggles to convert video in real time.
- `group_add` gives the container the host's `render`/`video` groups, otherwise it can't open the GPU device.
- Libraries are mounted from `/mnt/storage` (the mergerfs pool).

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
