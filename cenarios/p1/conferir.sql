-- objeto: chamados.treino_fraude
WITH foto AS (
    SELECT max(dt_venda)::date AS dia FROM public.fato_pedidos
),
pedidos AS (
    SELECT f.id_pedido,
           min(f.sk_pessoa)          AS sk_pessoa,
           min(f.dt_venda)           AS dt_venda,
           sum(f.valor_total)        AS valor_total,
           count(*)                  AS qtd_itens,
           min(f.sk_forma_pagamento) AS sk_forma_pagamento,
           min(f.sk_localidade)      AS sk_localidade,
           min(f.sk_dispositivo)     AS sk_dispositivo,
           bool_or(f.is_fraude)      AS is_fraude,
           max(f.dt_fraude)          AS dt_fraude
    FROM public.fato_pedidos f
    GROUP BY f.id_pedido
),
com_pessoa AS (
    SELECT pd.*, pe.id AS id_pessoa
    FROM pedidos pd
    JOIN public.dim_pessoas pe ON pe.sk_pessoa = pd.sk_pessoa
),
anteriores AS (
    -- o que se sabia no momento da compra: so os pedidos ANTERIORES do aparelho,
    -- e so as fraudes ja CONFIRMADAS (dt_fraude) antes da compra
    SELECT pd.id_pedido,
           count(x.id_pedido)                                                       AS pedidos,
           count(DISTINCT x.id_pessoa) FILTER (WHERE x.id_pessoa <> pd.id_pessoa)    AS outras_contas,
           avg(CASE WHEN x.is_fraude AND x.dt_fraude < pd.dt_venda THEN 1.0 ELSE 0 END)
               FILTER (WHERE x.id_pedido IS NOT NULL)                               AS taxa_fraude
    FROM com_pessoa pd
    LEFT JOIN com_pessoa x ON x.sk_dispositivo = pd.sk_dispositivo AND x.dt_venda < pd.dt_venda
    GROUP BY pd.id_pedido
),
certo AS (
    SELECT pd.id_pedido,
           pd.id_pessoa,
           pd.dt_venda,
           pd.valor_total,
           pd.qtd_itens::integer                    AS qtd_itens,
           fp.forma::text                           AS forma_pagamento,
           extract(hour FROM pd.dt_venda)::integer  AS hora_venda,
           NOT l.is_area_atendida                   AS is_fora_da_area,
           an.pedidos::integer                      AS qtd_pedidos_aparelho,
           an.outras_contas::integer                AS qtd_outras_contas_aparelho,
           an.taxa_fraude                           AS taxa_fraude_aparelho,
           CASE WHEN pd.dt_venda < foto.dia - 7 THEN pd.is_fraude END AS is_fraude,
           CASE WHEN pd.dt_venda < foto.dia - 60 THEN 'treino'
                WHEN pd.dt_venda < foto.dia - 7  THEN 'teste'
                ELSE 'sem_rotulo' END               AS particao
    FROM com_pessoa pd
    CROSS JOIN foto
    JOIN anteriores an                 ON an.id_pedido = pd.id_pedido
    JOIN public.dim_forma_pagamento fp ON fp.sk_forma_pagamento = pd.sk_forma_pagamento
    JOIN public.dim_localidade l       ON l.sk_localidade = pd.sk_localidade
),
aluno AS (
    SELECT id_pedido::integer AS id_pedido, id_pessoa::bigint AS id_pessoa, dt_venda::timestamp AS dt_venda,
           valor_total::numeric AS valor_total, qtd_itens::integer AS qtd_itens,
           forma_pagamento::text AS forma_pagamento, hora_venda::integer AS hora_venda,
           is_fora_da_area::boolean AS is_fora_da_area, qtd_pedidos_aparelho::integer AS qtd_pedidos_aparelho,
           qtd_outras_contas_aparelho::integer AS qtd_outras_contas_aparelho,
           taxa_fraude_aparelho::numeric AS taxa_fraude_aparelho,
           is_fraude::boolean AS is_fraude, particao::text AS particao
    FROM chamados.treino_fraude
),
par AS (
    SELECT c.id_pedido,
           c.taxa_fraude_aparelho AS taxa_certa, a.taxa_fraude_aparelho AS taxa_aluno,
           (a.id_pessoa IS DISTINCT FROM c.id_pessoa)::int                       AS d_id_pessoa,
           (a.dt_venda IS DISTINCT FROM c.dt_venda)::int                         AS d_dt_venda,
           (a.valor_total IS DISTINCT FROM c.valor_total)::int                   AS d_valor_total,
           (a.qtd_itens IS DISTINCT FROM c.qtd_itens)::int                       AS d_qtd_itens,
           (a.forma_pagamento IS DISTINCT FROM c.forma_pagamento)::int           AS d_forma_pagamento,
           (a.hora_venda IS DISTINCT FROM c.hora_venda)::int                     AS d_hora_venda,
           (a.is_fora_da_area IS DISTINCT FROM c.is_fora_da_area)::int           AS d_is_fora_da_area,
           (a.qtd_pedidos_aparelho IS DISTINCT FROM c.qtd_pedidos_aparelho)::int AS d_qtd_pedidos_aparelho,
           (a.qtd_outras_contas_aparelho IS DISTINCT FROM c.qtd_outras_contas_aparelho)::int AS d_qtd_outras_contas_aparelho,
           (a.is_fraude IS DISTINCT FROM c.is_fraude)::int                       AS d_is_fraude,
           (a.particao IS DISTINCT FROM c.particao)::int                         AS d_particao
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
           (SELECT count(*) FROM par
             WHERE (taxa_aluno IS NULL) <> (taxa_certa IS NULL)
                OR abs(taxa_aluno - taxa_certa) > 0.001)                    AS do_futuro,
           (SELECT count(*) FROM par WHERE taxa_certa IS NULL AND taxa_aluno = 0) AS zeros,
           (SELECT count(taxa_aluno) FROM par)                            AS preenchidos,
           (SELECT id_pedido FROM par
             WHERE (taxa_aluno IS NULL) <> (taxa_certa IS NULL)
                OR abs(taxa_aluno - taxa_certa) > 0.001
             ORDER BY abs(COALESCE(taxa_aluno, 0) - COALESCE(taxa_certa, 0)) DESC, id_pedido
             LIMIT 1)                                                     AS exemplo,
           (SELECT string_agg(coluna, ', ' ORDER BY ordem) FROM (
                SELECT v.ordem, v.coluna, v.n FROM (SELECT
                    sum(d_id_pessoa) AS a1, sum(d_dt_venda) AS a2, sum(d_valor_total) AS a3, sum(d_qtd_itens) AS a4,
                    sum(d_forma_pagamento) AS a5, sum(d_hora_venda) AS a6, sum(d_is_fora_da_area) AS a7,
                    sum(d_qtd_pedidos_aparelho) AS a8, sum(d_qtd_outras_contas_aparelho) AS a9,
                    sum(d_is_fraude) AS a10, sum(d_particao) AS a11 FROM par) s,
                LATERAL (VALUES (1, 'id_pessoa', a1), (2, 'dt_venda', a2), (3, 'valor_total', a3), (4, 'qtd_itens', a4),
                                (5, 'forma_pagamento', a5), (6, 'hora_venda', a6), (7, 'is_fora_da_area', a7),
                                (8, 'qtd_pedidos_aparelho', a8), (9, 'qtd_outras_contas_aparelho', a9),
                                (10, 'is_fraude', a10), (11, 'particao', a11)) v(ordem, coluna, n)
                WHERE v.n > 0) m)                                         AS mudaram
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, linhas = esperados AND pedidos = linhas AND faltam = 0 AND sobram = 0,
        CASE WHEN linhas = esperados AND pedidos = linhas AND faltam = 0 AND sobram = 0
             THEN format('um pedido por linha: os %s pedidos, nenhum repetido', esperados)
             ELSE format('a view tem %s linhas para %s pedidos (eram %s, um por linha): faltam %s, sobram %s',
                         linhas, pedidos, esperados, faltam, sobram) END),
    (2, do_futuro = 0,
        CASE WHEN do_futuro = 0
             THEN 'toda coluna usa só o que se sabia no momento da compra'
             WHEN preenchidos = 0
             THEN 'a taxa_fraude_aparelho ficou vazia em todos os pedidos: ela continua no modelo, com o que se sabia na compra'
             WHEN do_futuro = zeros
             THEN format('%s pedido(s) sem nada para calcular aparecem com 0: sem pedido anterior, a taxa fica vazia (nula)', zeros)
             ELSE format('%s pedido(s) não batem com o que se sabia no momento da compra (por exemplo, o pedido %s)',
                         do_futuro, exemplo) END),
    (3, mudaram IS NULL,
        CASE WHEN mudaram IS NULL
             THEN 'as outras colunas continuam iguais, inclusive o rótulo e a partição'
             ELSE format('mudaram colunas que já estavam certas: %s', mudaram) END)
) v(i, ok, texto)
ORDER BY v.i;
