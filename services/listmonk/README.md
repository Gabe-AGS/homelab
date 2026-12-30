# Listmonk

Newsletter and mailing lists for Miracolo Transportes.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 127.0.0.1:8094 |

## Notes on the config

- Postgres 17 with a healthcheck; the app only starts once the DB is ready.
- The start command runs `--install --idempotent` and `--upgrade` every time. First start creates the database, and after an image update the database gets migrated automatically.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
