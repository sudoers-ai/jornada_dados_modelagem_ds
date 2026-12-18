**Dica 3: como resolver.** Comece assim e siga o mesmo molde:
`SELECT 'chave repetida' AS teste, count(*) AS falhas FROM (SELECT data, transportadora FROM chamados.peso_dia GROUP BY 1, 2 HAVING count(*) > 1) x UNION ALL SELECT 'coluna vazia', count(*) FROM chamados.peso_dia WHERE peso_kg IS NULL OR qtd_pedidos IS NULL`.
Para o dia faltando, monte a grade (`dim_tempo` × `dim_transportadora`, do menor ao maior
`dt_saida` da `fato_entregas`) e conte o que não está na tabela. Para o peso absurdo, mais
de 200 kg por pedido (o maior da história fica perto de 150). Para bater com a origem, some
a `fato_entregas` por dia e transportadora e compare com `IS DISTINCT FROM`.
Depois: `make sql f=chamados/s3.sql` e `make conferir c=s3`.
