# Nextcloud (Miracolo Transportes)

The file cloud for [Miracolo Transportes](https://miracolotransportes.com), with their logo and colors. They use it to store and share company documents.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 127.0.0.1:8099 |

## Notes on the config

- Four containers: Postgres 17, Redis (with a password) for caching and file locking, the app, and a separate `cron` container that runs Nextcloud's background jobs.
- The app waits for Postgres to be **healthy** before starting (`depends_on` + `condition: service_healthy`).
- HTTPS ends at Cloudflare, so `OVERWRITEPROTOCOL: https` and `TRUSTED_PROXIES` make Nextcloud generate `https://` links and trust the forwarded client IP.
- Files are on the HDD pool, and uploads of up to 16 GB are allowed.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
