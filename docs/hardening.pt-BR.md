# Restringindo as interfaces de administração à Tailscale

[English](hardening.md)

A maioria dos serviços desse servidor escutava em `0.0.0.0`, ou seja, em todas as interfaces de rede. Nada estava acessível pela internet (não há redirecionamento de porta nem IPv6 público), mas qualquer aparelho no Wi-Fi de casa conseguia acessar o Radarr, o qBittorrent, o Cockpit, o painel do Pi-hole e o MariaDB.

Como toda a administração já é feita pela Tailscale, cada serviço agora escuta apenas nas interfaces de que realmente precisa.

## Levantamento

```bash
sudo ss -tlnpH | awk '{print $4, $6}' | grep -vE '^(127\.|\[::1\]|100\.)' | sort -u
ip -6 addr show scope global      # fd7a:... é o endereço da Tailscale, não é público
```

Também conferi as rotas do Cloudflare Tunnel, já que todos os sites públicos precisavam continuar funcionando. Todas apontam para `localhost`, exceto o painel do Minecraft, que aponta para o IP da Tailscale.

## Regra de bind

| Tipo de serviço | Escuta em | Motivo |
| --- | --- | --- |
| Interfaces de administração (*arr, Glance, Immich, Filebrowser, Cockpit) | IP da Tailscale | Só meus aparelhos usam |
| Públicos pela Cloudflare (Mealie, BentoPDF, Nextcloud) | `127.0.0.1`, mais o IP da Tailscale quando o Glance tem link | O cloudflared roda no mesmo host |
| MariaDB | `127.0.0.1` e `172.17.0.1` | O host e os containers do WordPress (`host.docker.internal`) |
| DNS do Pi-hole (53), SSH (22), Jellyfin, Jellyseerr | Todas as interfaces | A casa toda precisa de DNS, o SSH é o acesso de reserva se a Tailscale falhar, e Jellyfin e Jellyseerr já são públicos, com autenticação própria e fail2ban |

## Serviços que iniciam antes da Tailscale

Um serviço preso ao IP da Tailscale falha no boot com "cannot assign requested address" se iniciar antes de o `tailscaled` configurar a interface. Permitir bind em endereço não local resolve isso para todos os serviços:

```bash
echo 'net.ipv4.ip_nonlocal_bind = 1' | sudo tee /etc/sysctl.d/90-nonlocal-bind.conf
sudo sysctl --system
```

Um reboot completo confirmou que todos os serviços sobem corretamente.

## Configuração por serviço

**Serviços Docker:** o mapeamento de porta em cada `docker-compose.yml` (já aplicado nos arquivos em [`services/`](../services)):

```yaml
ports:
  - "TAILSCALE_IP:7878:7878"      # interface de administração, só Tailscale
  - "127.0.0.1:9925:9000"         # app público, acessado pelo túnel
```

**Caddy** (HTTPS do Vaultwarden na tailnet): uma diretiva `bind` em cada bloco do `/etc/caddy/Caddyfile`:

```
https://meu-servidor.minha-tailnet.ts.net:8087 {
    bind TAILSCALE_IP
    ...
}
```

**Navidrome:** drop-in do systemd em `/etc/systemd/system/navidrome.service.d/listen.conf`:

```ini
[Service]
Environment=ND_ADDRESS=TAILSCALE_IP
```

**Cockpit:** iniciado por um socket do systemd, então o drop-in fica no socket, em `/etc/systemd/system/cockpit.socket.d/listen.conf`. O `ListenStream=` vazio zera o valor padrão:

```ini
[Socket]
ListenStream=
ListenStream=TAILSCALE_IP:9090
FreeBind=yes
```

**Interface web do Pi-hole** (o DNS continua disponível para a rede local):

```bash
sudo pihole-FTL --config webserver.port '127.0.0.1:80o,TAILSCALE_IP:80o,TAILSCALE_IP:443os'
```

**MariaDB:** no `/etc/my.cnf.d/server.cnf` (aceita vários endereços):

```ini
bind-address = 127.0.0.1,172.17.0.1
```

**qBittorrent:** aqui a ordem importa. Radarr, Sonarr e Lidarr acessavam o qBittorrent por `host.docker.internal`, então primeiro o host do cliente de download deles foi trocado para o IP da Tailscale, e só depois o endereço da interface web do qBittorrent foi fixado no IP da Tailscale. As opções de ignorar autenticação também foram desativadas.

**Serviços próprios em Python** ([painel do Minecraft](https://github.com/Gabe-AGS/minecraft-control-panel) e a [API do atualizador](../scripts/docker-updater)): `LISTEN=TAILSCALE_IP` nos arquivos de ambiente.

## Resultado

Depois de um reboot, os únicos serviços acessíveis pela rede local são SSH, DNS, Jellyfin e Jellyseerr. O resto fica restrito à Tailscale ou ao localhost, e todos os sites públicos continuam funcionando.

[← voltar para o homelab](../README.pt-BR.md)
