**Dica 1: onde olhar.** Ache um cliente que entra na conta de 1º de julho com
exatamente 3 pedidos e liste os pedidos dele, com a hora:
`SELECT c.id_pedido, c.dt_criado FROM public.fato_ciclo_pedido c JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa WHERE p.id = <o id> ORDER BY 2;`
Algum pedido é do próprio dia 1º?
