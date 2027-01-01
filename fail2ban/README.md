# fail2ban

Seven jails run on the server: `sshd`, `caddy`, `mariadb`, `pihole`, `qbittorrent`, `jellyfin` and `jellyseerr`.

Jellyfin and Jellyseerr are the interesting ones, because they sit behind the Cloudflare Tunnel. Their bans go to Cloudflare through the API instead of the local firewall. The full story is in [docs/case-study-fail2ban-cloudflare.md](../docs/case-study-fail2ban-cloudflare.md).

| File | Goes to |
| --- | --- |
| `jail.local.example` | `/etc/fail2ban/jail.local` |
| `jail.d/jellyfin.local.example` | `/etc/fail2ban/jail.d/jellyfin.local` (chmod 600) |
| `filter.d/jellyfin.conf` | `/etc/fail2ban/filter.d/jellyfin.conf` |

The token and zone ID are placeholders. Create the token in Cloudflare with permission to edit firewall rules for that one zone only.
