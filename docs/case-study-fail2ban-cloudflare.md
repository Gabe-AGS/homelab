# fail2ban that never banned anyone

[Português](case-study-fail2ban-cloudflare.pt-BR.md)

Jellyfin and Jellyseerr are the only apps my family uses from outside the house, so they're public through the Cloudflare Tunnel. I had fail2ban jails for both from the start. When I finally tested them, they had never banned a single address.

## What was wrong

There were three problems stacked on top of each other.

**1. Jellyfin was logging the wrong IP.** Behind the tunnel, every request reaches Jellyfin from `cloudflared` on the same machine, so the log said every failed login came from `127.0.0.1`. fail2ban can't do anything useful with that. Jellyfin has a setting for this: *Dashboard → Networking → Known proxies*. With `127.0.0.1` in there, Jellyfin trusts the `X-Forwarded-For` header and logs the visitor's real address.

**2. The regex didn't match.** The log line looks like this:

```
Authentication request for "someone" has been denied (IP: "203.0.113.50").
```

The IP has quotes around it, and my filter didn't expect them. `fail2ban-regex` is the tool that shows this. It reported 0 matches until I made the quotes optional:

```
failregex = Authentication request for .* has been denied \(IP: "?<HOST>"?\)
```

**3. Even a working ban wouldn't block anything.** This was the one I didn't see coming. A normal fail2ban ban adds a firewall rule on the server. But the attacker never connects to my server. They connect to Cloudflare, and Cloudflare connects to my server from inside the tunnel. A local firewall rule against the real IP does nothing.

The fix is to ban at Cloudflare. fail2ban ships a `cloudflare-token` action that uses the Cloudflare API to add a block rule for that IP. I created an API token limited to this zone's firewall settings and used that action in the Jellyfin and Jellyseerr jails.

## Smaller fixes along the way

- Jellyfin runs in Docker, so I switched its log driver to `journald` with a tag. fail2ban reads the journal and I don't need to mount log files.
- My `ignoreip` had the wrong home network range. It's now `127.0.0.1/8 ::1 192.168.x.0/24 100.64.0.0/10`, so the house and my Tailscale devices can never get banned.
- The jail file with the Cloudflare token is `chmod 600`.

## How to check it works

```bash
sudo fail2ban-regex systemd-journal /etc/fail2ban/filter.d/jellyfin.conf   # should show matches
sudo fail2ban-client status jellyfin
```

Then fail a login a few times from your phone on mobile data (not from home, it's in `ignoreip`) and look for the IP under Security → WAF → Tools in Cloudflare.

## What I took from it

- A security tool you've never seen trigger isn't protecting you. Test it.
- Behind a reverse proxy or tunnel, always check which IP the app actually logs.
- Think about where the traffic really comes from before deciding where to block it.

The configs are in [`fail2ban/`](../fail2ban).
