DROP TABLE IF EXISTS analytics.ds_coorte;

CREATE TABLE analytics.ds_coorte AS
WITH periodo AS (
    SELECT min(dt_criado)::date AS inicio, max(dt_criado)::date AS fim
    FROM public.fato_ciclo_pedido
),
meses AS (
    -- so meses COMPLETOS, como na etapa 5
    SELECT m::date AS mes
    FROM periodo,
         generate_series(date_trunc('month', inicio), date_trunc('month', fim), interval '1 month') AS m
    WHERE m::date >= inicio
      AND (m + interval '1 month' - interval '1 day')::date <= fim
),
validos AS (
    -- compras que valem (sem cancelados e devolvidos), so nos meses completos
    SELECT p.id AS id_pessoa, date_trunc('month', c.dt_criado)::date AS mes
    FROM public.fato_ciclo_pedido c
    JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
    WHERE c.status_atual NOT IN ('cancelado', 'devolvido')
      AND date_trunc('month', c.dt_criado)::date IN (SELECT mes FROM meses)
),
coorte AS (
    -- a COORTE de cada cliente: o mes da sua PRIMEIRA compra valida
    SELECT id_pessoa, min(mes) AS coorte_mes
    FROM validos
    GROUP BY id_pessoa
),
tamanho AS (
    SELECT coorte_mes, count(*) AS qtd_clientes
    FROM coorte
    GROUP BY coorte_mes
),
grade AS (
    -- a GRADE: cada coorte em cada mes a partir dela (o triangulo de retencao)
    SELECT t.coorte_mes,
           ((extract(year FROM m.mes) - extract(year FROM t.coorte_mes)) * 12
             + extract(month FROM m.mes) - extract(month FROM t.coorte_mes))::integer AS mes_offset,
           t.qtd_clientes,
           m.mes AS mes_atividade
    FROM tamanho t
    JOIN meses m ON m.mes >= t.coorte_mes
),
ativos AS (
    -- quantos clientes de cada coorte compraram em cada mes
    SELECT c.coorte_mes, v.mes AS mes_atividade, count(DISTINCT v.id_pessoa) AS qtd_ativos
    FROM validos v
    JOIN coorte c ON c.id_pessoa = v.id_pessoa
    GROUP BY c.coorte_mes, v.mes
)
SELECT g.coorte_mes,
       g.mes_offset,
       g.qtd_clientes::integer,
       COALESCE(a.qtd_ativos, 0)::integer                               AS qtd_ativos,
       round(COALESCE(a.qtd_ativos, 0)::numeric / g.qtd_clientes, 3)     AS taxa_retencao
FROM grade g
LEFT JOIN ativos a ON a.coorte_mes = g.coorte_mes AND a.mes_atividade = g.mes_atividade;

ALTER TABLE analytics.ds_coorte ADD PRIMARY KEY (coorte_mes, mes_offset);
