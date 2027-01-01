# Os HDs que ficavam desconectando

[English](case-study-psu.md)

Esse foi o problema mais difícil que já tive com o servidor, principalmente porque cada teste apontava pra uma coisa diferente.

## O que acontecia

Depois de um tempo ligado, um dos discos simplesmente caía, como se alguém tivesse puxado o cabo. O que usava aquele disco parava de funcionar até eu reiniciar. Nunca acontecia logo depois de ligar, só depois de um tempo rodando.

Na época o servidor ainda era praticamente o PC antigo do meu pai, com a fonte original. Tinha o SSD de 120 GB e os HDs de 1 TB e 2 TB.

## O que eu tentei

**Cabo SATA.** O mais óbvio, então troquei. O problema voltou, e às vezes em *outro* disco.

**Portas SATA.** Mudei os discos de porta na placa-mãe. Continuou acontecendo, e uma vez quem caiu foi o SSD.

**Placa-mãe.** Nessa hora eu já tava quase certo que o controlador SATA tava morrendo e ia comprar outra placa.

**Fonte.** Antes de gastar com placa-mãe resolvi testar a fonte, porque era a peça mais velha e mais barata de trocar. Coloquei uma MSI MAG 650W e o problema sumiu. Nunca mais aconteceu.

## Por que era a fonte

O que eu devia ter percebido antes: **o problema mudava de lugar.** Cabo ruim ou disco morrendo falha sempre no mesmo dispositivo. Quando a falha pula entre discos, cabos e portas, o problema tá em algo que todos compartilham. E todos os discos compartilham duas coisas: a placa-mãe e a fonte.

Pelo que entendi, uma fonte velha com capacitores gastos não consegue segurar os 12V e 5V estáveis quando tem carga. Os HDs puxam 12V pro motor, e a tensão pode cair por um instante. Isso já basta pra um disco reiniciar, e o Linux entende como se o disco tivesse sumido. Caía o disco que estivesse no conector mais fraco naquele momento. Isso também explica por que só acontecia depois de um tempo ligado.

## O que eu faria diferente da próxima vez

- Olhar o log do kernel logo de cara: `journalctl -k | grep -iE 'ata[0-9]|reset|offline'` mostra qual disco reiniciou e quando
- Ver o SMART com `smartctl -a /dev/sdX`. Se o `UDMA_CRC_Error_Count` fica subindo, provavelmente é o cabo. Se o disco tá saudável mas fica reiniciando, o problema tá em outro lugar
- Se vários dispositivos falham, pensar no que eles têm em comum em vez de testar um por um
- Testar primeiro a peça compartilhada mais barata

Fonte velha nem sempre morre com fumaça e estouro. Às vezes ela só faz todo o resto parecer quebrado.
