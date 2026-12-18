DROP TABLE IF EXISTS analytics.ds_receita_uf;

-- A VERSAO CORRETA. A consulta que a IA sugeriu (no notebook) conta as LINHAS
-- de fato_pedidos como se fossem pedidos; como ha uma linha por ITEM, o numero
-- de pedidos fica inflado e o ticket medio, errado. O grao certo e o PEDIDO:
-- count(DISTINCT id_pedido).
CREATE TABLE analytics.ds_receita_uf AS
SELECT l.uf                                                        AS uf,
       count(DISTINCT fp.id_pedido)::integer                       AS qtd_pedidos,
       sum(fp.valor_total)                                         AS receita,
       round(sum(fp.valor_total) / count(DISTINCT fp.id_pedido), 2) AS ticket_medio
FROM public.fato_pedidos fp
JOIN public.dim_localidade l ON l.sk_localidade = fp.sk_localidade
GROUP BY l.uf;

ALTER TABLE analytics.ds_receita_uf ADD PRIMARY KEY (uf);
