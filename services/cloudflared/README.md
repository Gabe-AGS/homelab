# cloudflared

The Cloudflare Tunnel connector. It makes an outbound connection to Cloudflare, so the websites are online without opening any port on the router.

| | |
| --- | --- |
| **Access** | n/a (it's the way in) |
| **Port** | none |

## Notes on the config

- `network_mode: host` so it can reach services that only listen on `127.0.0.1` (Nextcloud, Copyparty, Listmonk, WordPress…).
- 12 public hostnames are configured in the Cloudflare Zero Trust dashboard, not in this file.
- The tunnel token is in `.env`. Anyone with it can run my tunnel, so it never goes in git.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
