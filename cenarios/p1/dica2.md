**Dica 2: o que está errado.** A `taxa_fraude_aparelho` vem do CTE `aparelho`, que agrupa
**todos** os pedidos do aparelho: os que vieram depois da compra e o próprio pedido, com o
rótulo dele. Um aparelho usado uma vez só, numa fraude, já nasce com taxa 1. E há uma
segunda camada: um pedido anterior só conta como fraude depois que a fraude foi
**confirmada**, e a data disso está na `fato_pedidos` (`dt_fraude`).
