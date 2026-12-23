# 📐 Modelagem — os desenhos e as respostas

> ⬅️ [README principal](../README.md)

Esta pasta guarda o **desenho** do que você recebe e do que você constrói.
Você vai consultá-la durante a trilha inteira.

| Pasta / arquivo | O que é | Quando usar |
|---|---|---|
| [`dbml/dw_recebido.dbml`](./dbml/dw_recebido.dbml) | o Data Warehouse que você **recebe**: 7 dimensões e 4 fatos, com a explicação de cada coluna | etapa 1, e sempre que tiver dúvida sobre uma coluna do DW |
| [`dbml/analytics.dbml`](./dbml/analytics.dbml) | o **contrato** das nove tabelas que você constrói: grão, colunas e a regra de cada uma | etapas 3 a 11. É este arquivo que o `make conferir` lê |
| [`img/`](./img/) | os dois modelos desenhados como diagrama | para olhar sem abrir o `.dbml` |

## Como ver um `.dbml` como diagrama

As imagens prontas estão em `img/`. Para navegar com zoom, abra
[dbdiagram.io/d](https://dbdiagram.io/d), apague o exemplo que aparece à
esquerda e cole o conteúdo do arquivo. O diagrama se desenha sozinho.

![O DW recebido](./img/dw_recebido.svg)

![A camada analítica](./img/analytics.svg)

## Como ler o contrato

Cada tabela do `analytics.dbml` começa com um comentário que diz o **grão**, e
cada coluna tem uma nota com a **regra**:

```text
// GRAO: 1 linha por cliente por dia.
Table fs_cliente {
  id_pessoa bigint [not null]
  data date [not null, note: '...']
  qtd_pedidos_total integer [note: 'pedidos feitos ANTES deste dia']
  ...
  indexes {
    (id_pessoa, data) [pk]     <- a chave: o grão em forma de colunas
  }
}
```

A conferência usa o contrato de três formas: as colunas e os tipos têm que
existir; a chave (`pk`) não pode se repetir; e o conteúdo é comparado com uma
**referência**.

O notebook de cada etapa já traz o SQL da tabela, comentado, para você ler e
rodar. (A exceção é a etapa 11: lá o notebook traz uma consulta **com um defeito**, feita
por IA, e você grava a versão corrigida.)

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=N` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.
