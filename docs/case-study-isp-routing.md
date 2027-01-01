# The site that was down only for me

[Português](case-study-isp-routing.pt-BR.md)

One afternoon my Glance dashboard showed miracolotransportes.com as "Timed out". I couldn't open it at home, and I couldn't open it on my phone with mobile data either. So I assumed the server or the site was broken.

## Ruling out my side, one layer at a time

1. **The server.** Load was low, every container was up, `dmesg` had no disk errors, storage was fine.
2. **The site.** `curl` to the WordPress container on `127.0.0.1` answered normally. The site was running.
3. **The tunnel.** `cloudflared` was connected and the other sites on the same tunnel worked.
4. **Outside checks.** Online tools that test from many countries (check-host.net) loaded the site fine from everywhere, including São Paulo.
5. **The exact addresses.** The domain resolved to two Cloudflare IPs. Ping and TCP 443 to those two failed from my connection and from my phone's carrier. Other Cloudflare IPs, including the one for my other domain, worked from the same machine.
6. **My own security.** Maybe fail2ban or the firewall had blocked them? No jail had any bans, and neither `nft` nor `iptables` had rules for those addresses.

## Conclusion

Everything on my side worked. The traffic to two specific Cloudflare addresses was being dropped somewhere between my providers and Cloudflare. Visitors on other networks could reach the site normally. The only things I could do were test through a VPN exit in another country to confirm it, and report the two addresses to the ISP.

One thing I did change: Glance runs at home, so its check followed the same broken path and showed the site as down. A monitor should check the service directly, and an outside check should be a separate one, so I can tell "my site is down" apart from "my internet can't reach it".

## What I took from it

- Go layer by layer: machine, service, tunnel, outside world. Each step halves the places the problem can be.
- "I can't open it" and "it's down" are different statements. Test from another network.
- Rule out your own security tools before blaming someone else.
