DROP TABLE IF EXISTS analytics.ds_metricas_mes;

CREATE TABLE analytics.ds_metricas_mes AS
WITH periodo AS (
    SELECT min(dt_criado)::date AS inicio, max(dt_criado)::date AS fim
    FROM public.fato_ciclo_pedido
),
meses AS (
    SELECT m::date AS mes
    FROM periodo,
         generate_series(date_trunc('month', inicio), date_trunc('month', fim), interval '1 month') AS m
    WHERE m::date >= inicio
      AND (m + interval '1 month' - interval '1 day')::date <= fim
),
validos AS (
    SELECT p.id AS id_pessoa, c.id_pedido, c.valor_total,
           date_trunc('month', c.dt_criado)::date AS mes
    FROM public.fato_ciclo_pedido c
    JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
    WHERE c.status_atual NOT IN ('cancelado', 'devolvido')
      AND date_trunc('month', c.dt_criado)::date IN (SELECT mes FROM meses)
),
mensal AS (
    SELECT mes,
           sum(valor_total)            AS receita,
           count(DISTINCT id_pedido)   AS qtd_pedidos,
           count(DISTINCT id_pessoa)   AS qtd_clientes_ativos
    FROM validos
    GROUP BY mes
),
novos AS (
    -- clientes cuja PRIMEIRA compra valida cai no mes. A primeira compra olha
    -- TODOS os meses, inclusive marco (parcial): quem estreou em marco nao e
    -- "novo" no primeiro mes completo. So os meses completos viram linha (o
    -- LEFT JOIN la embaixo e sobre 'mensal', que ja exclui marco).
    SELECT mes_inicio AS mes, count(*) AS qtd_novos
    FROM (
        SELECT p.id AS id_pessoa,
               min(date_trunc('month', c.dt_criado)::date) AS mes_inicio
        FROM public.fato_ciclo_pedido c
        JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
        WHERE c.status_atual NOT IN ('cancelado', 'devolvido')
        GROUP BY p.id
    ) p
    GROUP BY mes_inicio
)
SELECT m.mes,
       m.receita,
       m.qtd_pedidos::integer,
       m.qtd_clientes_ativos::integer,
       round(m.receita / m.qtd_pedidos, 2)                     AS ticket_medio,
       COALESCE(n.qtd_novos, 0)::integer                       AS qtd_novos_clientes,
       -- uma metrica acumulada: a receita somada mes a mes
       sum(m.receita) OVER (ORDER BY m.mes)                    AS receita_acumulada
FROM mensal m
LEFT JOIN novos n ON n.mes = m.mes;

ALTER TABLE analytics.ds_metricas_mes ADD PRIMARY KEY (mes);
