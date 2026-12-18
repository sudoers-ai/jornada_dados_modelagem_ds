# Tem cliente comprando rápido demais?

**De:** Marta, da Prevenção a Fraude

> Quem compra com cartão clonado costuma comprar várias vezes seguidas, antes que o dono
> perceba. Criamos uma regra: se o cliente fez **2 pedidos ou mais nas 24 horas antes** da
> compra, ela vai para a análise manual. A regra lê a coluna `qtd_pedidos_24h` da view
> `chamados.velocidade_pedidos`. Rodei no histórico e ela mandou para a fila **4.034 dos
> 5.000 pedidos**, e 384 deles eram a **primeira compra** do cliente. Como alguém faz 2
> pedidos antes da primeira compra? A equipe não dá conta, e eu não confio mais no número.

**Está resolvido quando:** a `qtd_pedidos_24h` de cada pedido é o número de **pedidos** que o mesmo cliente fez nas **24 horas antes** da compra, sem contar a própria compra, e o resto da view continua igual.

## O que você recebeu

* a view `chamados.velocidade_pedidos`, que já está no banco;
* o arquivo **`chamados/p2.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🟡 Pleno: o pedido traz o sintoma, e a causa é sua para descobrir.

1. Reproduza a fila no banco (`make psql` ou numa célula de notebook):
   `SELECT count(*) FROM chamados.velocidade_pedidos WHERE qtd_pedidos_24h >= 2;`
2. Escolha pedidos da fila e refaça a conta na mão, com a `public.fato_pedidos`. Pode haver
   mais de um motivo: confira a conta em casos diferentes antes de mexer.
3. Corrija a consulta em `chamados/p2.sql` e salve.
4. Recrie a view: `make sql f=chamados/p2.sql`
5. Confira: `make conferir c=p2`

Não mexa nas tabelas do DW: o problema está na consulta.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Aula 13 - Feature Engineering](https://www.youtube.com/watch?v=vG9AvjKCO5w)
- [Aula 05 - Modelos baseados em regras](https://www.youtube.com/watch?v=_OwnSEzR_6M)
<!-- videos:fim -->
