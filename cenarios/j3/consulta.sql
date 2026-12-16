-- ==========================================================================
-- Chamado j3: o grafico de peso por dia (Logistica)
--
-- Este arquivo cria a view chamados.peso_por_dia. Corrija a consulta AQUI e rode:
--     make sql f=chamados/j3.sql
-- Depois confira:
--     make conferir c=j3
-- O original fica em cenarios/j3/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.peso_por_dia;

CREATE VIEW chamados.peso_por_dia AS
SELECT t.data,
       tr.nome                                AS transportadora,
       d.qtd_pedidos,
       round(d.peso_total_gramas / 1000.0, 2) AS peso_kg
FROM public.fato_peso_diario d
JOIN public.dim_tempo t           ON t.sk_tempo = d.sk_tempo
JOIN public.dim_transportadora tr ON tr.sk_transportadora = d.sk_transportadora
WHERE t.data BETWEEN DATE '2026-03-07' AND DATE '2026-09-01'
ORDER BY tr.nome, t.data;
