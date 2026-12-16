# O gráfico de peso por dia tem buracos

**De:** Paulo, da Logística

> O gráfico de peso por dia de cada transportadora sai da view `chamados.peso_por_dia`.
> Nos dias em que a transportadora não mandou caminhão, o dia simplesmente some: a
> linha do gráfico liga um dia ao outro, e a média da semana fica alta demais. Quero
> **uma linha para cada dia e cada transportadora**, do primeiro ao último dia de
> entregas (de 07/03 a 01/09/2026), com **zero** nos dias sem caminhão. E os totais
> não podem mudar.

**Está resolvido quando:** todo dia do período tem uma linha para cada transportadora, os dias sem caminhão aparecem com zero, e os totais continuam os mesmos.

## O que você recebeu

* a view `chamados.peso_por_dia`, que já está no banco;
* o arquivo **`chamados/j3.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

1. Veja o problema no banco (`make psql` ou numa célula de notebook):
   `SELECT transportadora, count(*) AS dias FROM chamados.peso_por_dia GROUP BY 1;`
2. Corrija a consulta em `chamados/j3.sql` e salve.
3. Recrie a view: `make sql f=chamados/j3.sql`
4. Confira: `make conferir c=j3`

Não mexa nas tabelas do DW: o problema está na consulta.
