# Fechando as páginas de administração pro Wi-Fi

[English](hardening.md)

Por muito tempo quase todo serviço desse servidor escutava em `0.0.0.0`, que significa "responder em todas as redes". Nada estava aberto pra internet (sem redirecionamento de porta e sem IPv6 público), mas qualquer um no meu Wi-Fi conseguia chegar no Radarr, qBittorrent, Cockpit, painel do Pi-hole, MariaDB e por aí vai. Visita, TV smart, celular com vírus: todo mundo.

Como eu já administro tudo pela Tailscale, fechei cada serviço só pras redes que ele realmente precisa.

## Passo 1: ver o que tá aberto de verdade

```bash
sudo ss -tlnpH | awk '{print $4, $6}' | grep -vE '^(127\.|\[::1\]|100\.)' | sort -u
ip -6 addr show scope global      # tem IPv6 público? (fd7a:... é da Tailscale, não é público)
```

Isso me deu a lista. Depois conferi as rotas do Cloudflare Tunnel, porque todo site público tinha que continuar funcionando: todas apontam pra `localhost`, menos o painel do Minecraft, que aponta pro IP da Tailscale.

## A regra

| Tipo de serviço | Escuta em | Por quê |
| --- | --- | --- |
| Páginas de administração (*arr, Glance, Immich, Filebrowser, Cockpit…) | Só IP da Tailscale | Só meus aparelhos precisam |
| Públicos pela Cloudflare (Mealie, BentoPDF, Nextcloud…) | `127.0.0.1` (+ IP da Tailscale se o Glance tem link) | O cloudflared roda na mesma máquina, então localhost basta |
| MariaDB | `127.0.0.1` + `172.17.0.1` | O próprio servidor e os containers do WordPress (`host.docker.internal`) |
| DNS do Pi-hole (53), SSH (22), Jellyfin, Jellyseerr | tudo, de propósito | A casa precisa de DNS, o SSH é minha entrada se a Tailscale cair, e Jellyfin/Jellyseerr já são públicos com login próprio + fail2ban |

## O pulo do gato: prender num IP que ainda não existe

Se um serviço prende no IP da Tailscale e inicia antes da Tailscale no boot, ele falha com "cannot assign requested address". Uma configuração do kernel resolve pra todos:

```bash
echo 'net.ipv4.ip_nonlocal_bind = 1' | sudo tee /etc/sysctl.d/90-nonlocal-bind.conf
sudo sysctl --system
```

Reiniciei depois pra ter certeza. Tudo voltou sozinho.

## Como cada um foi feito

**Serviços Docker:** só a linha da porta em cada `docker-compose.yml` (os arquivos em [`services/`](../services) já estão assim):

```yaml
ports:
  - "TAILSCALE_IP:7878:7878"      # painel de administração, só Tailscale
  - "127.0.0.1:9925:9000"         # app público, pro túnel
```

**Caddy** (Vaultwarden com HTTPS na tailnet): uma linha `bind` em cada bloco do `/etc/caddy/Caddyfile`:

```
https://meu-servidor.minha-tailnet.ts.net:8087 {
    bind TAILSCALE_IP
    ...
}
```

**Navidrome:** um override do systemd, `/etc/systemd/system/navidrome.service.d/listen.conf`:

```ini
[Service]
Environment=ND_ADDRESS=TAILSCALE_IP
```

**Cockpit:** ele é iniciado por um socket do systemd, então o override vai no socket, `/etc/systemd/system/cockpit.socket.d/listen.conf`. O `ListenStream=` vazio apaga o padrão antes:

```ini
[Socket]
ListenStream=
ListenStream=TAILSCALE_IP:9090
FreeBind=yes
```

**Painel do Pi-hole** (o DNS continua aberto pra casa toda):

```bash
sudo pihole-FTL --config webserver.port '127.0.0.1:80o,TAILSCALE_IP:80o,TAILSCALE_IP:443os'
```

**MariaDB:** no `/etc/my.cnf.d/server.cnf` (o MariaDB aceita mais de um endereço):

```ini
bind-address = 127.0.0.1,172.17.0.1
```

**qBittorrent:** esse precisava de ordem. Radarr, Sonarr e Lidarr acessavam o qBittorrent por `host.docker.internal`, então primeiro troquei o host do cliente de download deles pro IP da Tailscale, e só depois coloquei o endereço da interface web do qBittorrent no IP da Tailscale. Aproveitei e desliguei as opções de "pular autenticação".

**Meus serviços em Python** (o [painel do Minecraft](https://github.com/Gabe-AGS/minecraft-control-panel) e a [API do atualizador](../scripts/docker-updater)): `LISTEN=TAILSCALE_IP` nos arquivos de ambiente.

## Resultado

Depois de reiniciar, as únicas coisas respondendo no Wi-Fi são SSH, DNS, Jellyfin e Jellyseerr. O resto é só Tailscale ou só localhost, e todos os sites públicos continuam funcionando.

[← voltar pro homelab](../README.pt-BR.md)
