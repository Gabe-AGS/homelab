# O fail2ban que nunca baniu ninguém

[English](case-study-fail2ban-cloudflare.md)

Jellyfin e Jellyseerr são os únicos apps que a minha família usa fora de casa, então eles ficam públicos pelo Cloudflare Tunnel. Eu tinha jails do fail2ban pros dois desde o começo. Quando finalmente testei, eles nunca tinham banido nenhum endereço.

## O que estava errado

Eram três problemas, um em cima do outro.

**1. O Jellyfin registrava o IP errado.** Atrás do túnel, toda requisição chega no Jellyfin vinda do `cloudflared` na mesma máquina, então o log dizia que todo login errado vinha de `127.0.0.1`. O fail2ban não tem o que fazer com isso. O Jellyfin tem uma opção pra isso: *Painel → Rede → Proxies conhecidos*. Com `127.0.0.1` ali, ele confia no cabeçalho `X-Forwarded-For` e registra o endereço real de quem acessou.

**2. A regex não batia.** A linha do log é assim:

```
Authentication request for "someone" has been denied (IP: "203.0.113.50").
```

O IP vem entre aspas, e o meu filtro não esperava isso. O `fail2ban-regex` mostra esse tipo de coisa. Ele dava 0 resultados até eu deixar as aspas opcionais:

```
failregex = Authentication request for .* has been denied \(IP: "?<HOST>"?\)
```

**3. Mesmo funcionando, o ban não bloquearia nada.** Esse eu não tinha previsto. Um ban normal do fail2ban cria uma regra de firewall no servidor. Só que o atacante nunca conecta no meu servidor. Ele conecta na Cloudflare, e a Cloudflare conecta no servidor por dentro do túnel. Uma regra local contra o IP real não faz nada.

A solução é banir na Cloudflare. O fail2ban já vem com a ação `cloudflare-token`, que usa a API da Cloudflare pra bloquear aquele IP. Criei um token de API com permissão só pro firewall dessa zona e usei essa ação nas jails do Jellyfin e do Jellyseerr.

## Ajustes menores no caminho

- O Jellyfin roda em Docker, então mudei o driver de log pra `journald` com uma tag. O fail2ban lê o journal e eu não preciso montar arquivo de log.
- O `ignoreip` estava com a faixa errada da rede de casa. Agora é `127.0.0.1/8 ::1 192.168.x.0/24 100.64.0.0/10`, então a casa e os meus aparelhos no Tailscale nunca são banidos.
- O arquivo da jail com o token da Cloudflare está com `chmod 600`.

## Como testar

```bash
sudo fail2ban-regex systemd-journal /etc/fail2ban/filter.d/jellyfin.conf   # tem que mostrar resultados
sudo fail2ban-client status jellyfin
```

Depois erre o login algumas vezes pelo celular no 4G/5G (não de casa, que está no `ignoreip`) e procure o IP em Security → WAF → Tools na Cloudflare.

## O que eu aprendi

- Uma ferramenta de segurança que você nunca viu funcionar não está te protegendo. Teste.
- Atrás de proxy reverso ou túnel, sempre confira qual IP o app realmente registra.
- Pense de onde o tráfego vem de verdade antes de decidir onde bloquear.

As configurações estão em [`fail2ban/`](../fail2ban).
