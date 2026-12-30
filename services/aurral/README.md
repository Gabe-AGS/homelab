# Aurral

A nicer way to discover and request music, on top of Lidarr.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 3030 → 3001 |

## Notes on the config

- Talks to Lidarr through `host.docker.internal:8686` with Lidarr's API key (in `.env`).
- The music folder is mounted **read-only** (`:ro`), since it only needs to see what I already have.

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
