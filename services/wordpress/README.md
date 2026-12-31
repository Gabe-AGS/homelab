# WordPress (projetobr.com, retired)

This used to run [projetobr.com](https://projetobr.com). It's been replaced by a [static DOS-style page](../site), so it's no longer public. I keep the config here for reference.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 8092 → 80 |

## Notes on the config

- The database is the MariaDB installed on the host, reached through `host.docker.internal:3306`.
- HTTPS ends at Cloudflare, so a line in `WORDPRESS_CONFIG_EXTRA` checks `X-Forwarded-Proto` and tells WordPress the visit is HTTPS. Without it you get redirect loops.
- `DISABLE_WP_CRON` turns off WordPress's built-in cron, which normally runs on page visits.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
