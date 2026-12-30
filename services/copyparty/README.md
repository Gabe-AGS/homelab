# Copyparty (Miracolo Transportes)

A simple upload page where Miracolo Transportes receives documents. Much easier for them than a full Nextcloud account.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 127.0.0.1:3923 |

## Notes on the config

- `xff-hdr: cf-connecting-ip` makes the logs show the visitor's real IP instead of Cloudflare's.
- Two accounts: admin sees everything, the company user only sees the `recebidos` folder.
- Interface in Portuguese (`lang: por`).
- Passwords in the real config should be hashed (`--ah-alg argon2`).

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
