-- ==========================================================================
-- Chamado p2: a contagem de pedidos nas ultimas 24 horas (Prevencao a Fraudes)
--
-- Este arquivo cria a view chamados.velocidade_pedidos. Corrija a consulta AQUI e rode:
--     make sql f=chamados/p2.sql
-- Depois confira:
--     make conferir c=p2
-- O original fica em cenarios/p2/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.velocidade_pedidos;

CREATE VIEW chamados.velocidade_pedidos AS
WITH pedidos AS (
    -- um pedido por linha
    SELECT f.id_pedido,
           p.id               AS id_pessoa,
           min(f.sk_tempo)    AS sk_tempo,
           min(f.dt_venda)    AS dt_venda,
           sum(f.valor_total) AS valor_total
    FROM public.fato_pedidos f
    JOIN public.dim_pessoas p ON p.sk_pessoa = f.sk_pessoa
    GROUP BY f.id_pedido, p.id
)
SELECT pd.id_pedido,
       pd.id_pessoa,
       pd.dt_venda,
       pd.valor_total,
       -- quantos pedidos o cliente fez nas 24 horas antes desta compra
       (SELECT count(*)
          FROM public.fato_pedidos x
          JOIN public.dim_pessoas xp ON xp.sk_pessoa = x.sk_pessoa
         WHERE xp.id = pd.id_pessoa
           AND x.sk_tempo = pd.sk_tempo
           AND x.dt_venda <= pd.dt_venda)::integer AS qtd_pedidos_24h
FROM pedidos pd
ORDER BY pd.id_pedido;
