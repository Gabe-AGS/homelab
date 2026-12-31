# Closing the admin pages to the Wi-Fi

[Português](hardening.pt-BR.md)

For a long time almost every service on this server listened on `0.0.0.0`, which means "answer on every network". Nothing was open to the internet (no port forwarding, and no public IPv6), but anyone on my Wi-Fi could reach Radarr, qBittorrent, Cockpit, the Pi-hole admin page, MariaDB and so on. Visitors, a smart TV, a phone with malware on it: all of them.

Since I already manage everything through Tailscale, I closed it all down to just the networks each service actually needs.

## Step 1: see what's really open

```bash
sudo ss -tlnpH | awk '{print $4, $6}' | grep -vE '^(127\.|\[::1\]|100\.)' | sort -u
ip -6 addr show scope global      # any public IPv6? (fd7a:... is Tailscale, not public)
```

That gave me the list. Then I checked the Cloudflare Tunnel routes, because every public site has to keep working: they all point to `localhost`, except the Minecraft panel, which points to the Tailscale IP.

## The rule

| Kind of service | Listens on | Why |
| --- | --- | --- |
| Admin pages (*arr apps, Glance, Immich, Filebrowser, Cockpit…) | Tailscale IP only | Only my devices need them |
| Public through Cloudflare (Mealie, BentoPDF, Nextcloud…) | `127.0.0.1` (+ Tailscale IP if Glance links to it) | cloudflared runs on the same machine, so localhost is enough |
| MariaDB | `127.0.0.1` + `172.17.0.1` | The server itself, and the WordPress containers (`host.docker.internal`) |
| Pi-hole DNS (53), SSH (22), Jellyfin, Jellyseerr | everything, on purpose | The house needs DNS, SSH is my way in if Tailscale breaks, and Jellyfin/Jellyseerr are public anyway with their own login + fail2ban |

## The catch: binding to an IP that doesn't exist yet

If a service binds to the Tailscale IP and starts before Tailscale at boot, it fails with "cannot assign requested address". One kernel setting fixes it for everything:

```bash
echo 'net.ipv4.ip_nonlocal_bind = 1' | sudo tee /etc/sysctl.d/90-nonlocal-bind.conf
sudo sysctl --system
```

I rebooted afterwards to be sure. Everything came back up on its own.

## How each one was done

**Docker services:** just the port line in each `docker-compose.yml` (the files in [`services/`](../services) already have it):

```yaml
ports:
  - "TAILSCALE_IP:7878:7878"      # admin page, Tailscale only
  - "127.0.0.1:9925:9000"         # public app, for the tunnel
```

**Caddy** (Vaultwarden over HTTPS on the tailnet): a `bind` line in each site block of `/etc/caddy/Caddyfile`:

```
https://my-server.my-tailnet.ts.net:8087 {
    bind TAILSCALE_IP
    ...
}
```

**Navidrome:** a systemd override, `/etc/systemd/system/navidrome.service.d/listen.conf`:

```ini
[Service]
Environment=ND_ADDRESS=TAILSCALE_IP
```

**Cockpit:** it's started by a systemd socket, so the override goes on the socket, `/etc/systemd/system/cockpit.socket.d/listen.conf`. The empty `ListenStream=` clears the default first:

```ini
[Socket]
ListenStream=
ListenStream=TAILSCALE_IP:9090
FreeBind=yes
```

**Pi-hole admin page** (DNS stays open for the whole house):

```bash
sudo pihole-FTL --config webserver.port '127.0.0.1:80o,TAILSCALE_IP:80o,TAILSCALE_IP:443os'
```

**MariaDB:** in `/etc/my.cnf.d/server.cnf` (MariaDB accepts more than one address):

```ini
bind-address = 127.0.0.1,172.17.0.1
```

**qBittorrent:** this one needed an order. Radarr, Sonarr and Lidarr were reaching qBittorrent through `host.docker.internal`, so first I changed their download client host to the Tailscale IP, and only then set qBittorrent's Web UI address to the Tailscale IP. I also turned off the "bypass authentication" options while I was there.

**My own Python services** (the [Minecraft panel](https://github.com/Gabe-AGS/minecraft-control-panel) and the [updater API](../scripts/docker-updater)): `LISTEN=TAILSCALE_IP` in their env files.

## Result

After a reboot, the only things answering on the Wi-Fi are SSH, DNS, Jellyfin and Jellyseerr. Everything else is Tailscale-only or localhost-only, and every public site still works.

[← back to the homelab](../README.md)
