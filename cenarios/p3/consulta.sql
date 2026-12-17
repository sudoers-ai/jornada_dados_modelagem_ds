-- ==========================================================================
-- Chamado p3: a previsao de peso por transportadora (Planejamento de Frete)
--
-- Este arquivo cria a view chamados.previsao_peso. Corrija a consulta AQUI e rode:
--     make sql f=chamados/p3.sql
-- Depois confira:
--     make conferir c=p3
-- O original fica em cenarios/p3/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.previsao_peso;

CREATE VIEW chamados.previsao_peso AS
WITH grade AS (
    -- todo dia do periodo, para toda transportadora (tendo caminhao ou nao)
    SELECT t.sk_tempo, t.data, t.dia_semana, tr.sk_transportadora, tr.nome AS transportadora
    FROM public.dim_tempo t
    CROSS JOIN public.dim_transportadora tr
    WHERE t.data BETWEEN DATE '2026-03-07' AND DATE '2026-09-01'
),
serie AS (
    -- o peso de cada dia: zero quando nao saiu caminhao
    SELECT g.data, g.dia_semana, g.transportadora,
           round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2) AS peso_kg
    FROM grade g
    LEFT JOIN public.fato_peso_diario d
           ON d.sk_tempo = g.sk_tempo AND d.sk_transportadora = g.sk_transportadora
),
historico AS (
    -- as saidas de cada transportadora, com o dia da semana
    SELECT t.data, t.dia_semana, tr.nome AS transportadora,
           round(d.peso_total_gramas / 1000.0, 2) AS peso_kg
    FROM public.fato_peso_diario d
    JOIN public.dim_tempo t           ON t.sk_tempo = d.sk_tempo
    JOIN public.dim_transportadora tr ON tr.sk_transportadora = d.sk_transportadora
)
SELECT s.data,
       s.dia_semana,
       s.transportadora,
       s.peso_kg,
       -- a previsao: a media das 4 ultimas ocorrencias do mesmo dia da semana
       -- (so quando ja existem as 4; antes disso, fica vazia)
       (SELECT CASE WHEN count(*) = 4 THEN round(avg(u.peso_kg), 2) END
          FROM (SELECT h.peso_kg
                  FROM historico h
                 WHERE h.transportadora = s.transportadora
                   AND h.dia_semana = s.dia_semana
                   AND h.data < s.data
                 ORDER BY h.data DESC
                 LIMIT 4) u) AS previsao_kg
FROM serie s
ORDER BY s.transportadora, s.data;
