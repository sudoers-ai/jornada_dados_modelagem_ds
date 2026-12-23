DROP TABLE IF EXISTS analytics.fs_pedido_cesta;

CREATE TABLE analytics.fs_pedido_cesta AS
WITH itens AS (
    -- fato_pedidos tem 1 linha por ITEM; aqui cada linha ainda e um item
    SELECT fp.id_pedido,
           fp.id_produto,
           pr.descricao,
           pr.cat_desc,
           fp.qtde,
           fp.valor_total
    FROM public.fato_pedidos fp
    JOIN public.dim_produtos pr ON pr.sk_produto = fp.sk_produto
)
SELECT id_pedido,
       count(*)::integer                               AS qtd_linhas,
       sum(qtde)::integer                              AS qtd_itens,
       sum(valor_total)                                AS valor_total,
       -- um ARRAY: a lista dos produtos do pedido, em ordem
       array_agg(id_produto ORDER BY id_produto, valor_total) AS produtos_ids,
       -- outro ARRAY: as categorias distintas, em ordem
       array_agg(DISTINCT cat_desc::text ORDER BY cat_desc::text) AS categorias,
       -- um JSON: a cesta inteira, um objeto por item
       jsonb_agg(jsonb_build_object('id_produto', id_produto,
                                    'descricao',  descricao,
                                    'qtde',       qtde,
                                    'valor_total', valor_total)
                 ORDER BY id_produto, valor_total)     AS itens
FROM itens
GROUP BY id_pedido;

ALTER TABLE analytics.fs_pedido_cesta ADD PRIMARY KEY (id_pedido);
