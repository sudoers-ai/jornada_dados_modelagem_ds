-- objeto: chamados.velocidade_pedidos
WITH pedidos AS (
    SELECT f.id_pedido,
           p.id               AS id_pessoa,
           min(f.dt_venda)    AS dt_venda,
           sum(f.valor_total) AS valor_total
    FROM public.fato_pedidos f
    JOIN public.dim_pessoas p ON p.sk_pessoa = f.sk_pessoa
    GROUP BY f.id_pedido, p.id
),
certo AS (
    -- os PEDIDOS (nao os itens) do mesmo cliente nas 24 horas ANTES da compra,
    -- sem contar a propria compra
    SELECT pd.id_pedido, pd.id_pessoa, pd.dt_venda, pd.valor_total,
           count(x.id_pedido)                                       AS qtd,
           NOT EXISTS (SELECT 1 FROM pedidos y
                        WHERE y.id_pessoa = pd.id_pessoa AND y.dt_venda < pd.dt_venda) AS primeira
    FROM pedidos pd
    LEFT JOIN pedidos x
           ON x.id_pessoa = pd.id_pessoa
          AND x.dt_venda >= pd.dt_venda - interval '24 hours'
          AND x.dt_venda <  pd.dt_venda
    GROUP BY pd.id_pedido, pd.id_pessoa, pd.dt_venda, pd.valor_total
),
aluno AS (
    SELECT id_pedido::integer AS id_pedido, id_pessoa::bigint AS id_pessoa, dt_venda::timestamp AS dt_venda,
           valor_total::numeric AS valor_total, qtd_pedidos_24h::bigint AS qtd
    FROM chamados.velocidade_pedidos
),
par AS (
    SELECT c.id_pedido, c.id_pessoa, c.primeira, c.qtd AS qtd_certa, a.qtd AS qtd_aluno,
           (a.id_pessoa IS DISTINCT FROM c.id_pessoa)::int     AS d_id_pessoa,
           (a.dt_venda IS DISTINCT FROM c.dt_venda)::int       AS d_dt_venda,
           (a.valor_total IS DISTINCT FROM c.valor_total)::int AS d_valor_total
    FROM certo c
    JOIN aluno a USING (id_pedido)
),
n AS (
    SELECT (SELECT count(*) FROM aluno)                                   AS linhas,
           (SELECT count(DISTINCT id_pedido) FROM aluno)                  AS pedidos,
           (SELECT count(*) FROM certo)                                   AS esperados,
           (SELECT count(*) FROM certo
             WHERE id_pedido NOT IN (SELECT id_pedido FROM aluno WHERE id_pedido IS NOT NULL)) AS faltam,
           (SELECT count(*) FROM aluno
             WHERE id_pedido IS NULL OR id_pedido NOT IN (SELECT id_pedido FROM certo))      AS sobram,
           (SELECT count(*) FROM certo WHERE primeira)                    AS primeiras,
           (SELECT count(*) FROM par WHERE primeira AND qtd_aluno IS DISTINCT FROM 0)       AS primeiras_erradas,
           (SELECT count(*) FROM par WHERE qtd_aluno IS DISTINCT FROM qtd_certa)            AS erradas,
           (SELECT format('o pedido %s, do cliente %s', id_pedido, id_pessoa) FROM par
             WHERE qtd_aluno IS DISTINCT FROM qtd_certa
             ORDER BY primeira, abs(COALESCE(qtd_aluno, -1) - qtd_certa) DESC, id_pedido
             LIMIT 1)                                                     AS exemplo,
           (SELECT string_agg(coluna, ', ' ORDER BY ordem) FROM (
                SELECT v.ordem, v.coluna, v.n FROM (SELECT
                    sum(d_id_pessoa) AS a1, sum(d_dt_venda) AS a2, sum(d_valor_total) AS a3 FROM par) s,
                LATERAL (VALUES (1, 'id_pessoa', a1), (2, 'dt_venda', a2), (3, 'valor_total', a3)) v(ordem, coluna, n)
                WHERE v.n > 0) m)                                         AS mudaram
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, linhas = esperados AND pedidos = linhas AND faltam = 0 AND sobram = 0,
        CASE WHEN linhas = esperados AND pedidos = linhas AND faltam = 0 AND sobram = 0
             THEN format('um pedido por linha: os %s pedidos, nenhum repetido', esperados)
             ELSE format('a view tem %s linhas para %s pedidos (eram %s, um por linha): faltam %s, sobram %s',
                         linhas, pedidos, esperados, faltam, sobram) END),
    (2, primeiras_erradas = 0,
        CASE WHEN primeiras_erradas = 0
             THEN format('a primeira compra de cada cliente tem 0 (são %s)', primeiras)
             ELSE format('%s das %s primeiras compras de cliente não têm 0: antes da primeira compra não existe pedido nenhum',
                         primeiras_erradas, primeiras) END),
    (3, erradas = 0,
        CASE WHEN erradas = 0
             THEN 'a contagem bate em todos os pedidos: os pedidos do cliente nas 24 horas antes da compra'
             ELSE format('%s pedido(s) com a contagem errada (por exemplo, %s)', erradas, exemplo) END),
    (4, mudaram IS NULL,
        CASE WHEN mudaram IS NULL
             THEN 'as outras colunas continuam iguais'
             ELSE format('mudaram colunas que já estavam certas: %s', mudaram) END)
) v(i, ok, texto)
ORDER BY v.i;
