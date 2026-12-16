-- ==========================================================================
-- Chamado j2: o painel de clientes fieis (CRM)
--
-- Este arquivo cria a view chamados.clientes_fieis. Corrija a consulta AQUI e rode:
--     make sql f=chamados/j2.sql
-- Depois confira:
--     make conferir c=j2
-- O original fica em cenarios/j2/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.clientes_fieis;

CREATE VIEW chamados.clientes_fieis AS
WITH meses AS (
    SELECT generate_series(DATE '2026-04-01', DATE '2026-09-01', INTERVAL '1 month')::date AS dia
),
pedidos AS (
    SELECT p.id AS id_pessoa, c.dt_criado
    FROM public.fato_ciclo_pedido c
    JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
)
SELECT m.dia,
       count(fieis.id_pessoa) AS clientes_com_3_pedidos
FROM meses m
LEFT JOIN LATERAL (
    SELECT pe.id_pessoa
    FROM pedidos pe
    WHERE pe.dt_criado::date <= m.dia        -- os pedidos feitos ate o dia
    GROUP BY pe.id_pessoa
    HAVING count(*) >= 3
) fieis ON true
GROUP BY m.dia
ORDER BY m.dia;
