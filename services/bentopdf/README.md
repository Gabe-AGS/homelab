# BentoPDF

PDF tools: merge, split, compress, convert. The work happens in the browser, so the files don't get uploaded anywhere.

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 3183 → 8080 |

## Notes on the config

- Has a simple healthcheck (`nc -z` on its port), so Docker shows it as healthy or unhealthy.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
