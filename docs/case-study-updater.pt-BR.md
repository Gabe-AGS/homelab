# O script de atualização que pulou dois serviços por meses

[English](case-study-updater.md)

Eu tenho um script que baixa as imagens novas do Docker e recria os containers, e um botão no meu painel do Glance que roda ele. Ele sempre dizia que tinha terminado sem problema. Quando finalmente li linha por linha, dois serviços não eram atualizados fazia meses.

## O bug

O script antigo tinha uma lista de pastas pra atualizar. Quase todas estavam escritas como `/opt/docker/immich`, mas duas estavam sem a primeira barra:

```bash
opt/docker/copyparty
opt/docker/nextcloud
```

Sem a `/` esses caminhos são relativos, então o script procurava `opt/docker/copyparty` dentro da pasta de onde ele foi iniciado. Essa pasta não existe, o `cd` falhava e o script não verificava isso. Ele mostrava um erro que ninguém lia e seguia pro próximo serviço. Copyparty e Nextcloud, justamente os dois que guardam arquivos de outras pessoas, ficaram pra trás.

## A reescrita

- **Uma lista de nomes de projeto** em vez de caminhos. O script monta o caminho a partir de uma pasta base (`/opt/docker`), então um erro de digitação não vira caminho relativo.
- **Erro deixa de contar como sucesso.** Cada projeto que falha no pull ou no start é contado, e o script termina com a lista de falhas e um código de saída diferente de zero.
- **Aviso sobre projetos desconhecidos.** Qualquer coisa em `/opt/docker` que não esteja nas listas aparece como aviso, então um serviço novo não fica esquecido.
- **Alguns projetos são especiais.** O Minecraft só tem a imagem baixada (`PULL_ONLY`), porque reiniciar derrubaria os jogadores. Um projeto antigo que não uso está em `IGNORE`.
- **Horário no log** e `docker image prune` no final. A primeira execução liberou 7,17 GB de imagens antigas.

O botão do painel agora passa por uma API pequena com token e trava, então duas atualizações não rodam ao mesmo tempo, e tem um endpoint `/status` pra ver se uma está rodando.

## O que eu aprendi

- "Terminou" e "funcionou" não são a mesma coisa. Script que roda sozinho precisa avisar as falhas de forma clara.
- Só `set -e` não resolveria aqui. O importante é decidir o que conta como falha e deixar isso visível.
- Vale a pena reler scripts antigos. Esse parecia certo por meses.

Código: [`scripts/docker-updater/`](../scripts/docker-updater).
