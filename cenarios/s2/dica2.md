**Dica 2: o que está errado.** Tirar o `TRUNCATE` não basta. Com `ON CONFLICT DO NOTHING`
(ou um `WHERE data > ...` no fim), a carga continua calculando todos os dias desde março,
só para jogar quase tudo fora; com `ON CONFLICT DO UPDATE`, ainda regrava tudo. A noite
precisa percorrer só os dias novos. O cuidado está nas janelas (`OVER ate_ontem` e
`OVER ultimos_30`): elas somam as linhas da própria consulta. Se a grade começar no
primeiro dia novo, o `qtd_pedidos_total` recomeça do zero, e o `qtd_pedidos_30d` perde os
30 dias de antes.
