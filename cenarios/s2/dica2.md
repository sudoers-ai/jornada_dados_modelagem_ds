**Dica 2: o que está errado.** O `TRUNCATE` apaga o que já estava pronto, e um
`INSERT ... ON CONFLICT DO UPDATE` de todos os dias regrava tudo do mesmo jeito. O cuidado
está nas janelas (`OVER ate_ontem` e `OVER ultimos_30`): elas somam as linhas da própria
consulta. Se a grade começar no primeiro dia novo, o `qtd_pedidos_total` recomeça do zero,
e o `qtd_pedidos_30d` perde os 30 dias de antes.
