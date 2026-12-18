**Dica 1: onde olhar.** Antes de mexer no painel, veja como uma fraude chega ao DW. Na
`public.fato_pedidos`, compare, nos pedidos com `is_fraude`, a hora da compra (`dt_venda`)
com a hora em que a fraude foi confirmada (`dt_fraude`). E um pedido de ontem que ninguém
analisou ainda: o que o DW diz dele?
