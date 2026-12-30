# playit.gg agent

Gives the Minecraft server a public address without port forwarding. Cloudflare Tunnel is great for websites, but games need raw TCP.

| | |
| --- | --- |
| **Access** | n/a (it's the way in) |
| **Port** | none |

## Notes on the config

- `network_mode: host` so it can forward to `127.0.0.1:25565`.
- The agent's secret key is in `.env`.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
