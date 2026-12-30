# WordPress (Miracolo Transportes)

The website for [Miracolo Transportes](https://miracolotransportes.com).

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 127.0.0.1:8093 |

## Notes on the config

- Same setup as my site (host MariaDB, HTTPS fix for Cloudflare), with a few extra safety settings since it's a client's site:
- `DISALLOW_FILE_EDIT` removes the theme/plugin code editor from the admin panel.
- `no-new-privileges` and `init: true` on the container.
- `mem_limit: 2g` and a custom Apache MPM config to keep it from eating the server's RAM.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
