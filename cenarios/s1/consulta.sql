-- ==========================================================================
-- Chamado s1: a fraude da semana (Risco)
--
-- Este arquivo cria as views chamados.rotulo_fraude (a base, um pedido por linha)
-- e chamados.fraude_semanal (o painel). Corrija AQUI e rode:
--     make sql f=chamados/s1.sql
-- Depois confira:
--     make conferir c=s1
-- O original fica em cenarios/s1/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.fraude_semanal;
DROP VIEW IF EXISTS chamados.rotulo_fraude;

-- a base: um pedido por linha, com o rotulo de fraude
-- (o time de modelos treina com ela)
CREATE VIEW chamados.rotulo_fraude AS
SELECT f.id_pedido,
       min(f.dt_venda)      AS dt_venda,
       bool_or(f.is_fraude) AS is_fraude
FROM public.fato_pedidos f
GROUP BY f.id_pedido;

-- o painel da diretoria: a fraude de cada semana (de segunda a domingo)
CREATE VIEW chamados.fraude_semanal AS
SELECT date_trunc('week', dt_venda)::date                              AS semana,
       count(*)                                                        AS pedidos,
       count(is_fraude)                                                AS pedidos_com_rotulo,
       count(*) FILTER (WHERE is_fraude)                               AS fraudes,
       round(100.0 * count(*) FILTER (WHERE is_fraude) / count(*), 1)  AS taxa_fraude_pct
FROM chamados.rotulo_fraude
GROUP BY 1
ORDER BY 1;
