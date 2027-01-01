# homelab

[![checks](https://github.com/Gabe-AGS/homelab/actions/workflows/checks.yml/badge.svg)](https://github.com/Gabe-AGS/homelab/actions/workflows/checks.yml)

[Português](README.pt-BR.md)

This is my home server. It's my dad's old PC that I turned into a server running Arch Linux, and it ended up with way more stuff on it than I planned: our family photos, movies and series, a password manager, a Minecraft server for my in-laws to play with their, my website, and also the website and file cloud for [Miracolo Transportes](https://miracolotransportes.com).

I don't have access to the router, so nothing here uses port forwarding. Everything goes out through tunnels (more on that below).

![my Glance dashboard](docs/screenshots/glance-dashboard.png)

## Hardware

- Ryzen 3 3200G (the integrated GPU does the Jellyfin transcoding)
- 32 GB DDR4
- 120 GB SSD with Btrfs for the system
- 1 TB + 2 TB HDDs, ext4, joined into one ~2.7 TB folder with mergerfs (`/mnt/storage`)
- MSI MAG 650W power supply
- 4 GB of zram as swap

When I started it was the original PC: 4 GB of RAM and the old power supply. I've been upgrading it bit by bit. That old power supply gave me the worst problem I've had so far, I wrote about it [here](docs/case-study-psu.md).

There's no photo yet because the case is all rusty. I'll add one when I swap it.

## How it's reachable from outside

I can't open ports, and my ISP might have me behind CGNAT anyway, so I use three tunnels. All of them connect *out* from the server, so nothing has to come in through the router.

- **Cloudflare Tunnel** for the websites and web apps. 12 hostnames right now. Cloudflare handles HTTPS, DNS and the login pages.
- **playit.gg** for Minecraft. The game needs raw TCP, and doing that through Cloudflare would mean every friend installing cloudflared. With playit they just type an address.
- **Tailscale** for everything admin: SSH, the dashboard, the *arr apps, etc. None of that is public, only my devices can get to it.

```mermaid
flowchart TB
    visitor["People visiting the sites"] -->|HTTPS| cf["Cloudflare"] --> cfd["cloudflared"] --> web["websites and public apps"]
    friends["Friends playing"] -->|TCP| playit["playit.gg"] --> pa["playit agent"] --> mc["Minecraft"]
    me["Me (laptop / phone)"] -->|WireGuard| ts["Tailscale"] --> admin["admin stuff, SSH, dashboard"]
    web --> disks[("SSD + HDD pool")]
    admin --> disks
```

## What's running

Around 29 Docker containers, plus a few things installed directly on the system (Pi-hole, Tailscale, Caddy, MariaDB, qBittorrent, Navidrome, Jellyseerr).

**Media**
- [Jellyfin](services/jellyfin) for movies and series, and Jellyseerr so people can ask for stuff
- [Radarr](services/radarr), [Sonarr](services/sonarr), [Lidarr](services/lidarr), [Prowlarr](services/prowlarr) and qBittorrent to organize everything
- Navidrome for music, and [Aurral](services/aurral) to find new music for Lidarr

**Personal stuff**
- [Immich](services/immich): photo backup from our phones. A self-hosted alternative to Google Photos
- [Vaultwarden](services/vaultwarden): password manager (Bitwarden compatible), signups off
- [Mealie](services/mealie): recipes. It can import a recipe from a link using AI
- [Filebrowser](services/filebrowser), [BentoPDF](services/bentopdf) and [SearXNG](services/searxng) (my dashboard search bar uses it)

**Websites, and Miracolo Transportes**
- [projetobr.com](https://projetobr.com) is now a [static page that looks like an old DOS terminal](services/site), served by nginx in a locked-down container. It used to be [WordPress](services/wordpress)
- [WordPress](services/miracolo-wordpress) for [miracolotransportes.com](https://miracolotransportes.com)
- [Nextcloud](services/nextcloud) with their logo and colors, so the company has its own file cloud (Postgres + Redis + a cron container)
- [Copyparty](services/copyparty) as a simple page where they receive documents
- [Listmonk](services/listmonk) for newsletters
- MariaDB for both WordPress sites, Caddy for HTTPS inside the tailnet

| Their Nextcloud login | Files (customer documents blurred) |
| --- | --- |
| ![Nextcloud login page with the Miracolo Transportes logo](docs/screenshots/nextcloud-login.png) | ![Nextcloud files](docs/screenshots/nextcloud.png) |

**Games**
- [Minecraft](services/minecraft) with the COBBLEVERSE modpack (Pokémon inside Minecraft). It only runs when someone wants to play, and backs up the world every 6 hours
- [playit agent](services/playit) so friends can connect
- [minecraft-control-panel](https://github.com/Gabe-AGS/minecraft-control-panel): a little page I made so my father-in-law can turn the server on and off from his phone. It's in its own repo

**Keeping it all running**
- [Glance](services/glance) for the dashboard (the screenshot at the top), including the button that runs the [Docker updater](scripts/)
- Pi-hole as the DNS for all my devices, at home and on the tailnet, so ads get blocked everywhere without installing anything on each device. It blocks about 17% of ~84k queries a day
- [cloudflared](services/cloudflared), Tailscale, Cockpit
- fail2ban with 7 jails: SSH, Jellyfin, Jellyseerr, Caddy, Pi-hole, qBittorrent and MariaDB. Jellyfin and Jellyseerr matter most since they are public for my family and friends
- smartd watching the disks, plus a [disk health report by email](scripts/) every morning

## Screenshots

| Pi-hole | Cloudflare Tunnel |
| --- | --- |
| ![Pi-hole](docs/screenshots/pihole.png) | ![Cloudflare tunnel](docs/screenshots/cloudflare-tunnel.png) |

| Tailscale | Minecraft panel |
| --- | --- |
| ![Tailscale machines](docs/screenshots/tailscale.png) | ![control panel](docs/screenshots/control-panel.png) |

I blurred IPs, IDs and anything private.

## Automation

The [`scripts/`](scripts/) folder has the automation that handles routine maintenance:

- **Disk health emails:** smartd + a Bash script + systemd timers. A report every morning at 8am, a weekly one on Mondays, and an alert right away if a disk starts acting up.
- **Docker updater:** a button on my Glance dashboard calls a small token-protected Python API, which runs the update script in the background, one update at a time.

## Hardening

Every admin page (the *arr apps, Glance, Immich, Cockpit, Pi-hole, qBittorrent…) only answers on the Tailscale address, public apps only on `127.0.0.1` for the tunnel, and MariaDB only for the server and its containers. Only SSH, DNS, Jellyfin and Jellyseerr remain reachable from the Wi-Fi. Details in [docs/hardening.md](docs/hardening.md).

## How I make changes

The repo comes first, the server second:

1. Edit the file here in the repo, on my PC.
2. `git push`. GitHub Actions then checks the Bash scripts with shellcheck, the YAML with yamllint, every compose file with `docker compose config`, and the Python code ([workflow](.github/workflows/checks.yml)).
3. Only when the check is green do I apply the change on the server: copy the file over (replacing `TAILSCALE_IP` with the real address) and run `docker compose up -d`.

The checks only read the files in this repo and never touch the server. They catch syntax errors and common scripting mistakes, not whether a service actually works, so I still check the service after applying a change.

## About the configs

Every folder in `services/` has the `docker-compose.yml` I actually use, plus a short README about what the service does and anything interesting in its config. There are no passwords in here. Each one reads its secrets from a `.env` file, and the `.env.example` shows which variables you need. IPs and private hostnames got swapped for things like `TAILSCALE_IP` and `example.com`.

If you want to use one: copy the folder, `cp .env.example .env`, fill it in, `docker compose up -d`.

## Problems I've run into

- **Drives disconnecting at random.** Turned out to be the power supply. [Full story here](docs/case-study-psu.md).
- **A Git tool that connected but couldn't clone anything.** IPv6 MTU problem: small packets went through, big ones just disappeared. Switching to IPv4 fixed it.
- **A Docker network that overlapped my home network.** Docker gave one compose project `192.168.0.0/20`, which contains my `192.168.x.0/24`. You fix it with `default-address-pools` in `/etc/docker/daemon.json`.
- **No access to the router**, which is why the whole thing runs on tunnels.

## To do

- [ ] **Backups.** I don't really have any yet, just the Minecraft snapshots, and those sit on the same disks. I need to buy another HDD first, then the plan is restic with one local copy and one offsite.
- [x] ~~A lot of admin ports are still on `0.0.0.0`~~ Done: admin pages are Tailscale-only now ([how](docs/hardening.md))
- [ ] Some kind of alert when a service or disk dies (Uptime Kuma or ntfy)
- [ ] New case
