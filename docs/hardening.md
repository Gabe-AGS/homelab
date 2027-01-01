# Restricting admin interfaces to Tailscale

[Português](hardening.pt-BR.md)

Most services on this server used to listen on `0.0.0.0`, meaning every network interface. Nothing was reachable from the internet (there is no port forwarding and no public IPv6), but any device on the home Wi-Fi could reach Radarr, qBittorrent, Cockpit, the Pi-hole admin page and MariaDB.

All administration already happens over Tailscale, so each service now listens only on the interfaces it actually needs.

## Inventory

```bash
sudo ss -tlnpH | awk '{print $4, $6}' | grep -vE '^(127\.|\[::1\]|100\.)' | sort -u
ip -6 addr show scope global      # fd7a:... is the Tailscale address, not a public one
```

I also checked the Cloudflare Tunnel routes, since every public site had to keep working. All of them point to `localhost`, except the Minecraft panel, which points to the Tailscale IP.

## Binding policy

| Type of service | Listens on | Reason |
| --- | --- | --- |
| Admin interfaces (*arr apps, Glance, Immich, Filebrowser, Cockpit) | Tailscale IP | Only my devices use them |
| Public through Cloudflare (Mealie, BentoPDF, Nextcloud) | `127.0.0.1`, plus the Tailscale IP where Glance links to it | cloudflared runs on the same host |
| MariaDB | `127.0.0.1` and `172.17.0.1` | The host and the WordPress containers (`host.docker.internal`) |
| Pi-hole DNS (53), SSH (22), Jellyfin, Jellyseerr | All interfaces | DNS is needed by the whole house, SSH is the fallback if Tailscale fails, and Jellyfin and Jellyseerr are already public with their own authentication and fail2ban |

## Services starting before Tailscale

A service bound to the Tailscale IP fails at boot with "cannot assign requested address" if it starts before `tailscaled` has configured the interface. Allowing non-local binds solves this for every service:

```bash
echo 'net.ipv4.ip_nonlocal_bind = 1' | sudo tee /etc/sysctl.d/90-nonlocal-bind.conf
sudo sysctl --system
```

A full reboot confirmed that every service starts correctly.

## Configuration per service

**Docker services:** the port mapping in each `docker-compose.yml` (already applied to the files in [`services/`](../services)):

```yaml
ports:
  - "TAILSCALE_IP:7878:7878"      # admin interface, Tailscale only
  - "127.0.0.1:9925:9000"         # public app, reached through the tunnel
```

**Caddy** (HTTPS for Vaultwarden on the tailnet): a `bind` directive in each site block of `/etc/caddy/Caddyfile`:

```
https://my-server.my-tailnet.ts.net:8087 {
    bind TAILSCALE_IP
    ...
}
```

**Navidrome:** systemd drop-in at `/etc/systemd/system/navidrome.service.d/listen.conf`:

```ini
[Service]
Environment=ND_ADDRESS=TAILSCALE_IP
```

**Cockpit:** started through a systemd socket, so the drop-in goes on the socket, at `/etc/systemd/system/cockpit.socket.d/listen.conf`. The empty `ListenStream=` resets the default value:

```ini
[Socket]
ListenStream=
ListenStream=TAILSCALE_IP:9090
FreeBind=yes
```

**Pi-hole web interface** (DNS remains available to the LAN):

```bash
sudo pihole-FTL --config webserver.port '127.0.0.1:80o,TAILSCALE_IP:80o,TAILSCALE_IP:443os'
```

**MariaDB:** in `/etc/my.cnf.d/server.cnf` (multiple addresses are supported):

```ini
bind-address = 127.0.0.1,172.17.0.1
```

**qBittorrent:** the order matters here. Radarr, Sonarr and Lidarr reached qBittorrent through `host.docker.internal`, so their download client host was changed to the Tailscale IP first, and only then was the qBittorrent Web UI address set to the Tailscale IP. The authentication bypass options were also disabled.

**Custom Python services** ([Minecraft control panel](https://github.com/Gabe-AGS/minecraft-control-panel) and the [updater API](../scripts/docker-updater)): `LISTEN=TAILSCALE_IP` in their environment files.

## Result

After a reboot, the only services reachable from the LAN are SSH, DNS, Jellyfin and Jellyseerr. Everything else is limited to Tailscale or localhost, and all public sites still work.

[← back to the homelab](../README.md)
