# A lista da campanha tem cliente repetido

**De:** Marina, do Marketing

> Oi! Vamos mandar um brinde para todo mundo que comprou em **agosto de 2026**.
> Puxei a lista da view `chamados.lista_campanha`, mas tem cliente aparecendo
> duas vezes, cada vez com uma cidade diferente. Para onde eu mando o brinde?
> Preciso de **uma linha por cliente**, com o endereço de **hoje**, e sem deixar
> ninguém de fora.

**Está resolvido quando:** há uma linha por cliente que comprou em agosto, com a cidade e a UF de hoje, e ninguém ficou de fora.

## O que você recebeu

* a view `chamados.lista_campanha`, que já está no banco;
* o arquivo **`chamados/j1.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

1. Veja o problema no banco (`make psql` ou numa célula de notebook):
   `SELECT id_pessoa, count(*) FROM chamados.lista_campanha GROUP BY 1 HAVING count(*) > 1;`
2. Corrija a consulta em `chamados/j1.sql` e salve.
3. Recrie a view: `make sql f=chamados/j1.sql`
4. Confira: `make conferir c=j1`

Não mexa nas tabelas do DW: o problema está na consulta.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Modelagem Dimensional  Contexto e Evolução dos Dados](https://www.youtube.com/shorts/Pa35qsl8qfw) — corte rápido
<!-- videos:fim -->
