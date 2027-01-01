# Immich

Photo and video backup from our phones. A self-hosted alternative to Google Photos, with face recognition and search ("beach", "dog").

| | |
| --- | --- |
| **Access** | Tailscale |
| **Port** | 2283 |

## Notes on the config

- Four containers: the server, machine learning (faces and search), Valkey (Redis fork) and Postgres with vector search extensions.
- `mem_limit: 2g` on the server and the ML container, because the ML part can eat a lot of RAM while scanning a big library.
- `DB_STORAGE_TYPE: HDD` tells Postgres to tune itself for spinning disks.
- Photos are stored on the HDD pool (`UPLOAD_LOCATION` in `.env`).

## Running it

```bash
cp .env.example .env   # fill in the values
docker compose up -d
```

[← back to the homelab](../../README.md)
