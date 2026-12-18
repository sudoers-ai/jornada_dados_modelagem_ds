**Dica 2: o que está errado.** Nas duas views. Na `rotulo_fraude`, um pedido recente
sem fraude confirmada aparece como `false` ("não é fraude"), quando a verdade é "ainda não
sei". No painel, a taxa divide pelos `pedidos`, inclusive os que ainda não têm resposta.
Meça o prazo: `SELECT max(dt_fraude - dt_venda) FROM public.fato_pedidos WHERE is_fraude;`
