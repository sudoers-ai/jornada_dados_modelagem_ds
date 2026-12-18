-- ==========================================================================
-- Chamado s2: a carga noturna da chamados.cliente_dia (Engenharia de Dados)
--
-- Este arquivo cria a tabela chamados.cliente_dia, a carga que a preenche
-- (o procedimento chamados.carga_noturna) e roda a carga ate 31/08.
-- Corrija a carga AQUI e rode:
--     make sql f=chamados/s2.sql
-- Depois confira:
--     make conferir c=s2
-- O original fica em cenarios/s2/consulta.sql.
-- ==========================================================================
DROP PROCEDURE IF EXISTS chamados.carga_noturna(date);
DROP TABLE IF EXISTS chamados.cliente_dia;

-- uma linha por cliente por dia: como o cliente estava no INICIO do dia
CREATE TABLE chamados.cliente_dia (
    id_pessoa                 bigint  NOT NULL,
    data                      date    NOT NULL,
    dias_de_cadastro          integer NOT NULL,
    qtd_pedidos_total         integer NOT NULL,   -- pedidos antes do dia
    qtd_pedidos_30d           integer NOT NULL,   -- pedidos nos 30 dias antes do dia
    valor_medio_pedido        numeric(12,2),      -- nulo para quem ainda nao comprou
    dias_desde_ultimo_pedido  integer,            -- nulo para quem ainda nao comprou
    PRIMARY KEY (id_pessoa, data)
);

-- O agendador roda toda noite:  CALL chamados.carga_noturna(<o dia>);
-- e a tabela fica com todos os dias ate <o dia>, inclusive.
CREATE PROCEDURE chamados.carga_noturna(ate date)
LANGUAGE plpgsql
AS $$
BEGIN
    -- refaz tudo, desde o primeiro dia do DW (05/03/2026)
    TRUNCATE chamados.cliente_dia;

    INSERT INTO chamados.cliente_dia
    WITH pedidos AS (
        SELECT p.id AS id_pessoa, c.dt_criado, c.valor_total
        FROM public.fato_ciclo_pedido c
        JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
    ),
    clientes AS (
        SELECT id AS id_pessoa, min(created_at)::date AS dt_cadastro
        FROM public.dim_pessoas
        GROUP BY id
    ),
    grade AS (
        -- todo cliente, todo dia, desde o cadastro (ou desde 05/03) ate o dia pedido
        SELECT c.id_pessoa, c.dt_cadastro, t.data
        FROM clientes c
        JOIN public.dim_tempo t
          ON t.data BETWEEN GREATEST(c.dt_cadastro, DATE '2026-03-05') AND ate
    ),
    pedidos_dia AS (
        SELECT id_pessoa, dt_criado::date AS data, count(*) AS qtd, sum(valor_total) AS valor
        FROM pedidos
        GROUP BY 1, 2
    ),
    diario AS (
        SELECT g.id_pessoa, g.dt_cadastro, g.data,
               COALESCE(pd.qtd, 0)   AS qtd,
               COALESCE(pd.valor, 0) AS valor
        FROM grade g
        LEFT JOIN pedidos_dia pd ON pd.id_pessoa = g.id_pessoa AND pd.data = g.data
    )
    SELECT d.id_pessoa,
           d.data,
           d.data - d.dt_cadastro,
           COALESCE(sum(d.qtd) OVER ate_ontem, 0),
           COALESCE(sum(d.qtd) OVER ultimos_30, 0),
           round(sum(d.valor) OVER ate_ontem / NULLIF(sum(d.qtd) OVER ate_ontem, 0), 2),
           d.data - max(CASE WHEN d.qtd > 0 THEN d.data END) OVER ate_ontem
    FROM diario d
    WINDOW ate_ontem  AS (PARTITION BY d.id_pessoa ORDER BY d.data
                          ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING),
           ultimos_30 AS (PARTITION BY d.id_pessoa ORDER BY d.data
                          ROWS BETWEEN 30 PRECEDING AND 1 PRECEDING);
END;
$$;

-- a carga de ontem a noite
CALL chamados.carga_noturna(DATE '2026-08-31');
