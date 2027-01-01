# homelab

[![checks](https://github.com/Gabe-AGS/homelab/actions/workflows/checks.yml/badge.svg)](https://github.com/Gabe-AGS/homelab/actions/workflows/checks.yml)

[English](README.md)

Esse é meu servidor caseiro. É o PC antigo do meu pai que eu transformei em servidor com Arch Linux, e acabou tendo bem mais coisa do que eu planejava: as fotos da família, filmes e séries, gerenciador de senhas, um servidor de Minecraft pros meus cunhados jogarem com seus amigos, meu site, e também o site e a nuvem de arquivos da [Miracolo Transportes](https://miracolotransportes.com).

Não tenho acesso ao roteador, então nada aqui usa redirecionamento de porta. Tudo sai por túneis (explico melhor lá embaixo).

![meu painel no Glance](docs/screenshots/glance-dashboard.png)

## Hardware

- Ryzen 3 3200G (a GPU integrada faz a transcodificação do Jellyfin)
- 32 GB DDR4
- SSD de 120 GB com Btrfs pro sistema
- HDs de 1 TB + 2 TB, ext4, juntados numa pasta só de ~2,7 TB com mergerfs (`/mnt/storage`)
- Fonte MSI MAG 650W
- 4 GB de zram como swap

Quando comecei era o PC original mesmo: 4 GB de RAM e a fonte velha. Fui trocando as peças aos poucos. Essa fonte velha me deu o pior problema que já tive até agora, escrevi sobre isso [aqui](docs/case-study-psu.pt-BR.md).

Ainda não tem foto porque o gabinete tá todo enferrujado. Coloco quando trocar.

## Como ele é acessado de fora

Não consigo abrir portas, e a operadora talvez me coloque atrás de CGNAT de qualquer jeito, então uso três túneis. Todos conectam *de dentro pra fora*, então nada precisa entrar pelo roteador.

- **Cloudflare Tunnel** pros sites e apps web. São 12 endereços agora. A Cloudflare cuida do HTTPS, do DNS e das telas de login.
- **playit.gg** pro Minecraft. O jogo precisa de TCP puro, e fazer isso pela Cloudflare ia obrigar cada amigo a instalar o cloudflared. Com o playit é só digitar um endereço.
- **Tailscale** pra tudo de administração: SSH, o painel, os apps *arr etc. Nada disso é público, só meus aparelhos conseguem acessar.

```mermaid
flowchart TB
    visitor["Quem visita os sites"] -->|HTTPS| cf["Cloudflare"] --> cfd["cloudflared"] --> web["sites e apps públicos"]
    friends["Amigos jogando"] -->|TCP| playit["playit.gg"] --> pa["agente playit"] --> mc["Minecraft"]
    me["Eu (notebook / celular)"] -->|WireGuard| ts["Tailscale"] --> admin["administração, SSH, painel"]
    web --> disks[("SSD + HDs")]
    admin --> disks
```

## O que tá rodando

Uns 29 containers Docker, mais algumas coisas instaladas direto no sistema (Pi-hole, Tailscale, Caddy, MariaDB, qBittorrent, Navidrome, Jellyseerr).

**Mídia**
- [Jellyfin](services/jellyfin) pra filmes e séries, e o Jellyseerr pro pessoal pedir as coisas
- [Radarr](services/radarr), [Sonarr](services/sonarr), [Lidarr](services/lidarr), [Prowlarr](services/prowlarr) e qBittorrent pra organizar tudo
- Navidrome pra música, e [Aurral](services/aurral) pra achar música nova pro Lidarr

**Coisas pessoais**
- [Immich](services/immich): backup das fotos dos celulares. Uma alternativa self-hosted ao Google Fotos
- [Vaultwarden](services/vaultwarden): gerenciador de senhas (compatível com Bitwarden), cadastro desligado
- [Mealie](services/mealie): receitas. Ele importa receita de um link usando IA
- [Filebrowser](services/filebrowser), [BentoPDF](services/bentopdf) e [SearXNG](services/searxng) (a barra de busca do meu painel usa ele)

**Sites, e a Miracolo Transportes**
- [projetobr.com](https://projetobr.com) agora é uma [página estática que parece um terminal DOS antigo](services/site), servida pelo nginx num container travado. Antes era [WordPress](services/wordpress)
- [WordPress](services/miracolo-wordpress) do [miracolotransportes.com](https://miracolotransportes.com)
- [Nextcloud](services/nextcloud) com a logo e as cores deles, pra empresa ter a própria nuvem de arquivos (Postgres + Redis + um container de cron)
- [Copyparty](services/copyparty) como uma página simples onde eles recebem documentos
- [Listmonk](services/listmonk) pra newsletter
- MariaDB pros dois WordPress, Caddy pro HTTPS dentro da tailnet

| Login do Nextcloud deles | Arquivos (documentos de clientes borrados) |
| --- | --- |
| ![Tela de login do Nextcloud com a logo da Miracolo Transportes](docs/screenshots/nextcloud-login.png) | ![Arquivos no Nextcloud](docs/screenshots/nextcloud.png) |

**Jogos**
- [Minecraft](services/minecraft) com o modpack COBBLEVERSE (Pokémon dentro do Minecraft). Só fica ligado quando alguém quer jogar, e faz backup do mundo a cada 6 horas
- [Agente do playit](services/playit) pros amigos conectarem
- [minecraft-control-panel](https://github.com/Gabe-AGS/minecraft-control-panel): uma paginazinha que fiz pro meu sogro ligar e desligar o servidor pelo celular. Tá num repositório separado

**Pra manter tudo funcionando**
- [Glance](services/glance) pro painel (o print lá em cima), com o botão que roda o [atualizador do Docker](scripts/)
- Pi-hole como DNS de todos os meus aparelhos, em casa e na tailnet, então os anúncios são bloqueados em tudo sem instalar nada em cada aparelho. Bloqueia uns 17% de ~84 mil consultas por dia
- [cloudflared](services/cloudflared), Tailscale, Cockpit
- fail2ban com 7 jails: SSH, Jellyfin, Jellyseerr, Caddy, Pi-hole, qBittorrent e MariaDB. Jellyfin e Jellyseerr são os mais importantes porque ficam públicos pra família e amigos
- smartd vigiando os discos, mais um [relatório de saúde dos discos por e-mail](scripts/) toda manhã

## Prints

| Pi-hole | Cloudflare Tunnel |
| --- | --- |
| ![Pi-hole](docs/screenshots/pihole.png) | ![Túnel da Cloudflare](docs/screenshots/cloudflare-tunnel.png) |

| Tailscale | Painel do Minecraft |
| --- | --- |
| ![Máquinas na Tailscale](docs/screenshots/tailscale.png) | ![Painel de controle](docs/screenshots/control-panel.png) |

Borrei IPs, IDs e qualquer coisa privada.

## Automação

A pasta [`scripts/`](scripts/) tem a automação que cuida da manutenção de rotina:

- **E-mails de saúde dos discos:** smartd + um script em Bash + timers do systemd. Um relatório toda manhã às 8h, um semanal às segundas e um alerta na hora se algum disco começar a dar problema.
- **Atualizador do Docker:** um botão no meu painel Glance chama uma API pequena em Python, protegida por token, que roda o script de atualização em segundo plano, uma atualização por vez.

## Segurança

Toda página de administração (os *arr, Glance, Immich, Cockpit, Pi-hole, qBittorrent…) só responde no endereço da Tailscale, os apps públicos só no `127.0.0.1` pro túnel, e o MariaDB só pro servidor e os containers dele. Só SSH, DNS, Jellyfin e Jellyseerr continuam acessíveis pelo Wi-Fi. Detalhes em [docs/hardening.pt-BR.md](docs/hardening.pt-BR.md).

## Como eu faço mudanças

Primeiro o repositório, depois o servidor:

1. Edito o arquivo aqui no repositório, no meu PC.
2. `git push`. O GitHub Actions verifica os scripts Bash com shellcheck, o YAML com yamllint, cada arquivo compose com `docker compose config` e o código Python ([workflow](.github/workflows/checks.yml)).
3. Só quando a verificação fica verde eu aplico a mudança no servidor: copio o arquivo (trocando `TAILSCALE_IP` pelo endereço real) e rodo `docker compose up -d`.

As verificações só leem os arquivos deste repositório e nunca mexem no servidor. Elas pegam erros de sintaxe e erros comuns de script, não se o serviço funciona de verdade, então eu ainda confiro o serviço depois de aplicar a mudança.

## Sobre as configs

Cada pasta em `services/` tem o `docker-compose.yml` que eu uso de verdade e um README curto (em inglês) explicando o serviço e o que tem de interessante na config. Não tem senha nenhuma aqui. Cada um lê os segredos de um arquivo `.env`, e o `.env.example` mostra quais variáveis precisa. IPs e nomes privados viraram coisas tipo `TAILSCALE_IP` e `example.com`.

Se quiser usar algum: copia a pasta, `cp .env.example .env`, preenche, `docker compose up -d`.

## Problemas que já enfrentei

- **HDs desconectando do nada.** Era a fonte. [História completa aqui](docs/case-study-psu.pt-BR.md).
- **Uma ferramenta de Git que conectava mas não clonava nada.** Problema de MTU no IPv6: pacote pequeno passava, pacote grande sumia. Trocar pra IPv4 resolveu.
- **Uma rede do Docker por cima da rede de casa.** O Docker deu `192.168.0.0/20` pra um projeto do compose, e essa faixa inclui minha `192.168.x.0/24`. Resolve com `default-address-pools` no `/etc/docker/daemon.json`.
- **Sem acesso ao roteador**, por isso tudo roda em túnel.

## Pendências

- [ ] **Backup.** Ainda não tenho de verdade, só os snapshots do Minecraft, e eles ficam nos mesmos discos. Primeiro preciso comprar outro HD, depois o plano é restic com uma cópia local e uma fora de casa.
- [x] ~~Muita porta de administração ainda tá em `0.0.0.0`~~ Feito: as páginas de administração agora são só pela Tailscale ([como](docs/hardening.pt-BR.md))
- [ ] Algum alerta quando um serviço ou disco morrer (Uptime Kuma ou ntfy)
- [ ] Gabinete novo
