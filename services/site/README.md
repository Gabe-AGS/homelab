# projetobr.com (the DOS terminal site)

My website, [projetobr.com](https://projetobr.com). It used to be WordPress, now it's a single static page made to look like an old DOS terminal: green text, blinking cursor, and commands like `SOBRE`, `SERVICOS`, `SERVIDOR` and `DOGS`. It switches between Portuguese and English based on your browser (or `LANG EN` / `LANG PT`).

| | |
| --- | --- |
| **Access** | Public (Cloudflare Tunnel) |
| **Port** | 127.0.0.1:8095 |

## Why I replaced WordPress

The site was mostly a front page with links. A static page has no database, no login page and no plugins, so there's basically nothing to attack and nothing to update except nginx. It also loads instantly.

## Notes on the config

- Only listens on `127.0.0.1`. The only way in is the Cloudflare Tunnel running on the same machine.
- The site files are mounted **read-only**, and the container itself is `read_only` with `tmpfs` for the few folders nginx needs to write to.
- `cap_drop: ALL` and only the four capabilities nginx needs to start and drop to its own user. `no-new-privileges` on top.
- `security-headers.conf` adds the usual headers, including a Content Security Policy that only allows scripts from the page itself and fonts from jsdelivr.
- Updating the site is just copying a new `index.html` into `html/`. No restart needed.

## Running it

```bash
docker compose up -d
curl -sI http://127.0.0.1:8095 | head -1   # HTTP/1.1 200 OK
```

[← back to the homelab](../../README.md)
