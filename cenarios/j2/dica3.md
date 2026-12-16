**Dica 3: como resolver.** Troque a condição por `pe.dt_criado < m.dia`: um
`timestamp` antes da meia-noite que abre o dia. Outra saída é contar na
`analytics.fs_cliente`, no dia 1º de cada mês, quem tem `qtd_pedidos_total >= 3`.
Depois: `make sql f=chamados/j2.sql` e `make conferir c=j2`.
