# Vaultwarden

Password manager. It's a lightweight server that works with the official Bitwarden apps and browser extension.

| | |
| --- | --- |
| **Access** | Tailscale only (HTTPS on the tailnet name) |
| **Port** | 127.0.0.1:8081 |

## Notes on the config

- `SIGNUPS_ALLOWED=false`, so nobody can create an account on it.
- Only listens on `127.0.0.1`. It's served over HTTPS on my Tailscale hostname, because the Bitwarden web vault refuses to work over plain HTTP.
- Never exposed to the internet. If I'm away from home I use it through Tailscale.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
