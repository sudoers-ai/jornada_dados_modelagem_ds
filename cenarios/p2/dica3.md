**Dica 3: como resolver.** Conte pedidos, e não linhas: `count(DISTINCT x.id_pedido)`.
No lugar do `sk_tempo` e do `<=`, use uma janela que começa 24 horas antes da compra
(`interval '24 hours'`) e termina **antes** dela, sem incluí-la. As outras colunas ficam
como estão. Depois: `make sql f=chamados/p2.sql` e `make conferir c=p2`.
