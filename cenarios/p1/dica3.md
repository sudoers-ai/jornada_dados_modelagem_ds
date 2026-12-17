**Dica 3: como resolver.** Troque o CTE por uma subconsulta por pedido, como a da
`qtd_pedidos_aparelho`: a média, nos pedidos do mesmo aparelho feitos **antes** da compra,
de 1 quando o pedido era fraude **e** a fraude foi confirmada antes da compra, e 0 nos
outros casos. O CTE `pedidos` precisa trazer o `dt_fraude`. Sem pedido anterior, a média
fica nula: deixe assim. Depois: `make sql f=chamados/p1.sql` e `make conferir c=p1`.
