**Dica 2: o que está errado.** São três coisas, todas no `WHERE` e no `count` da
subconsulta: ela lê a `fato_pedidos`, que tem uma linha por **item**, e não por pedido; o
`x.dt_venda <= pd.dt_venda` inclui a **própria compra**; e o `x.sk_tempo = pd.sk_tempo` não
é "24 horas": o `sk_tempo` é o **dia do calendário**, então a compra das 0h10 não vê a das
23h50 da véspera.
