# Pi-hole e libvirt brigando pelo dnsmasq

[English](case-study-pihole-libvirt.md)

Depois que instalei o libvirt pra rodar algumas VMs, o log do Cockpit encheu de erros de dois serviços que não tinham nada a ver um com o outro.

## Os sintomas

```
libvirtd: internal error: Child process (... /usr/bin/dnsmasq --version) unexpected exit status 1
dnsmasq:  pihole-FTL is already running (PID 303477)!
dnsmasq:  Cannot open /etc/pihole/custom.list.tmp for writing ... Permission denied
dnsmasq:  Cannot open /etc/pihole/dnsmasq.conf.temp for writing ... Permission denied
```

Algumas mensagens vinham marcadas como `dnsmasq` mas falavam do `pihole-FTL`, e o libvirt falhava num simples `dnsmasq --version`.

## O que estava acontecendo

O motor de DNS do Pi-hole (FTL) é feito em cima do dnsmasq, e na minha instalação o comando `dnsmasq` acaba rodando o FTL. O serviço de rede do libvirt (`virtnetworkd`) inicia o próprio dnsmasq pra rede NAT padrão das VMs. Então, toda vez que o libvirt queria um servidor DHCP/DNS pras VMs, ele iniciava uma segunda cópia do Pi-hole. Essa cópia rodava com outro usuário, encontrava o Pi-hole de verdade já rodando e falhava ao escrever nos arquivos dele. O libvirt também não gostava da resposta do `--version` e registrava o próprio erro.

## A solução

As minhas VMs não usam a rede NAT do libvirt. Elas ficam ligadas direto na rede de casa por macvtap. Então o `virtnetworkd` não tinha função nenhuma:

```bash
sudo systemctl stop virtnetworkd
sudo systemctl mask virtnetworkd
```

Também corrigi o dono da pasta de log do Pi-hole, que as execuções com erro tinham bagunçado:

```bash
sudo mkdir -p /var/log/pihole
sudo chown pihole:pihole /var/log/pihole
sudo systemctl restart pihole-FTL
```

Os erros pararam, e tanto o Pi-hole quanto as VMs continuaram funcionando.

## O que eu aprendi

- Quando dois serviços sem relação quebram juntos, procure o que eles têm em comum. Aqui era um binário só.
- Confira o que um comando realmente é antes de confiar nele (`ls -l $(which dnsmasq)`).
- Desligue serviços que você não usa, principalmente os que iniciam outros programas sozinhos.
