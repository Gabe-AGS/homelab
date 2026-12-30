# Filebrowser

A web file manager for the storage pool, handy for grabbing or uploading a file from any browser.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 8091 |

## Notes on the config

- Only exposes `/mnt/storage/files`, not the whole disk.
- Its database and settings are mounted from the host, so they survive container updates.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
