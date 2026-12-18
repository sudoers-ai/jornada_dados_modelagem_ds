# A fraude caiu esta semana, podemos relaxar?

**De:** Teresa, diretora de Operações

> O painel de fraude por semana (a view `chamados.fraude_semanal`) mostra **2,4%** nesta
> semana. Nas seis semanas anteriores, ficou entre 7% e 9%. Estou pensando em tirar gente
> da equipe de análise, mas antes quero saber: a fraude caiu mesmo? A análise fecha todo
> caso em até uma semana. O painel sai da `chamados.rotulo_fraude`, um pedido por linha, que o time de modelos
> também usa para treinar o próximo modelo. Se o número estiver errado, quero a base e o
> painel certos: mostrando o que a gente já sabe, sem fingir que sabe o resto.

**Está resolvido quando:** na base, todo pedido ainda dentro do prazo de confirmação fica sem rótulo, seja qual for o rótulo de hoje, todos os outros continuam como estão e nenhum pedido sai; e o painel conta, em `pedidos_com_rotulo` e na taxa, só os pedidos com rótulo, deixando sem taxa a semana que ainda não tem nenhum.

## O que você recebeu

* as views `chamados.rotulo_fraude` e `chamados.fraude_semanal`, que já estão no banco;
* o arquivo **`chamados/s1.sql`**, que cria as duas. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🔴 Sênior: o pedido traz a pergunta, e a investigação e as decisões são suas.

1. Descubra, com dados, se a queda é de verdade (`make psql` ou numa célula de notebook).
   Comece por `SELECT * FROM chamados.fraude_semanal ORDER BY semana DESC;`
2. Decida, com o que você mediu, a partir de quando um pedido já tem resposta.
3. Corrija as duas views em `chamados/s1.sql` e salve.
4. Recrie: `make sql f=chamados/s1.sql`
5. Confira: `make conferir c=s1`

Não mexa nas tabelas do DW: o problema está nas views.
