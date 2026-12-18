# Quantos clientes tinham 3 pedidos ou mais em 1º de julho?

**De:** Clara, do CRM

> O painel de clientes fiéis (a view `chamados.clientes_fieis`) diz que, **em 1º de
> julho**, tínhamos 479 clientes com 3 pedidos ou mais. O relatório do CRM, que é
> tirado à meia-noite, dá um número menor. O painel promete o número **do início de
> cada dia 1º**. Quem está certo? Se for o painel, ele está errado em outros meses também?

**Está resolvido quando:** o número de cada mês (de abril a setembro) é o do início do dia 1º.

## O que você recebeu

* a view `chamados.clientes_fieis`, que já está no banco;
* o arquivo **`chamados/j2.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

1. Veja o problema no banco (`make psql` ou numa célula de notebook):
   `SELECT * FROM chamados.clientes_fieis;`
2. Corrija a consulta em `chamados/j2.sql` e salve.
3. Recrie a view: `make sql f=chamados/j2.sql`
4. Confira: `make conferir c=j2`

Não mexa nas tabelas do DW: o problema está na consulta.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Curso de SQL Básico 21 - Usando GROUP BY e HAVING](https://www.youtube.com/watch?v=OqJ2-qvVWQk)
<!-- videos:fim -->
