# SearXNG

Private metasearch engine. It asks several search engines at once without tracking me. My Glance dashboard's search bar uses it.

| | |
| --- | --- |
| **Access** | Tailscale only |
| **Port** | 127.0.0.1:8097 |

## Notes on the config

- `mem_limit: 256m`, with 2 uWSGI workers × 4 threads. Plenty for one household.
- Also joins the `glance_default` network, so Glance can health-check it by container name.

## Running it

```bash
docker compose up -d
```

[← back to the homelab](../../README.md)
