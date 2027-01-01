# Mandando newsletter de um servidor caseiro sem ser bloqueado

[English](case-study-listmonk-proton.md)

A Miracolo Transportes precisava mandar e-mails de prospecção pra empresas. Instalei o [listmonk](https://listmonk.app) no servidor e aprendi a maior parte das regras de envio de e-mail quebrando elas.

## Como ficou

- listmonk + Postgres no Docker, ouvindo só em `127.0.0.1`.
- O painel de admin só abre pelo Tailscale. O Cloudflare Tunnel publica só os caminhos públicos (`/subscription`, `/link`, `/campaign`, `/webhooks`, `/public`), então o login de admin nunca fica na internet.
- Os e-mails saem pela conta Proton Mail da empresa via SMTP (`smtp.protonmail.ch:587`, STARTTLS, com um token SMTP do Proton). Uma conexão residencial não consegue mandar e-mail direto: a porta 25 é bloqueada e IP residencial cai no spam.

A primeira opção foi o Amazon SES. A conta teve o acesso de produção negado, então deixei essa ideia de lado em vez de tentar contornar.

## O que deu errado e por quê

| O que aconteceu | Causa | Solução |
| --- | --- | --- |
| Formulário público de inscrição dava erro 500 | O listmonk subia antes do Postgres estar pronto | Health check no banco e `depends_on: condition: service_healthy` |
| `553 Sender address rejected` | O remetente não era um endereço daquela conta Proton | Remetente igual ao endereço do Proton |
| `450 too much mail` | O Proton bloqueia envio em rajada | Concorrência 1, taxa 1, lote de 2, janela de 2 por hora |
| Janela de 1 por hora travava | Rígida demais pro jeito que o listmonk monta os lotes | 2 por hora |
| Uma campanha foi marcada como concluída depois de um reboot | Lote de 1000: o lote em andamento se perdeu | Lotes pequenos e pausar campanhas antes de reiniciar |
| Muitos bounces | Metade da lista antiga de contatos estava morta | Verificar os endereços antes de importar, bloquear todo bounce, pausar com 3 ou mais bounces no dia |

## O que eu aprendi

- Mandar e-mail é principalmente reputação. Envio lento e limpo é melhor que envio rápido que queima o domínio.
- Leia o erro SMTP exato. 553 e 450 significam coisas completamente diferentes.
- Tarefas longas e reboot do servidor não combinam. Pause antes.
- Respeite descadastros e os limites do provedor. Eles existem por bons motivos.
