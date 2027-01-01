# O site que só estava fora do ar pra mim

[English](case-study-isp-routing.md)

Numa tarde o meu painel do Glance mostrou o miracolotransportes.com como "Timed out". Não abria em casa, e não abria no celular com dados móveis também. Então achei que o servidor ou o site tinham quebrado.

## Descartando o meu lado, uma camada de cada vez

1. **O servidor.** Carga baixa, todos os containers de pé, nenhum erro de disco no `dmesg`, armazenamento normal.
2. **O site.** Um `curl` no container do WordPress em `127.0.0.1` respondia normal. O site estava rodando.
3. **O túnel.** O `cloudflared` estava conectado e os outros sites no mesmo túnel funcionavam.
4. **Testes de fora.** Ferramentas online que testam de vários países (check-host.net) abriam o site de todo lugar, inclusive São Paulo.
5. **Os endereços exatos.** O domínio apontava pra dois IPs da Cloudflare. Ping e TCP 443 pra esses dois falhavam da minha conexão e da operadora do celular. Outros IPs da Cloudflare, inclusive o do meu outro domínio, funcionavam da mesma máquina.
6. **A minha própria segurança.** Será que o fail2ban ou o firewall tinham bloqueado? Nenhuma jail tinha ban, e nem `nft` nem `iptables` tinham regras pra esses endereços.

## Conclusão

Tudo do meu lado funcionava. O tráfego pra dois endereços específicos da Cloudflare estava sendo descartado em algum ponto entre as minhas operadoras e a Cloudflare. Quem estava em outras redes acessava o site normalmente. O que dava pra fazer era testar por uma VPN com saída em outro país pra confirmar e avisar a operadora sobre os dois endereços.

Uma coisa eu mudei: o Glance roda em casa, então o teste dele passava pelo mesmo caminho quebrado e mostrava o site como fora do ar. Um monitor deve testar o serviço direto, e um teste de fora deve ser separado, assim dá pra diferenciar "meu site caiu" de "minha internet não chega nele".

## O que eu aprendi

- Vá camada por camada: máquina, serviço, túnel, mundo de fora. Cada passo corta pela metade os lugares onde o problema pode estar.
- "Não consigo abrir" e "está fora do ar" são coisas diferentes. Teste de outra rede.
- Descarte as suas próprias ferramentas de segurança antes de culpar outra pessoa.
