-- objeto: chamados.peso_por_dia
WITH grade AS (
    SELECT t.data, tr.nome AS transportadora
    FROM public.dim_tempo t
    CROSS JOIN public.dim_transportadora tr
    WHERE t.data BETWEEN DATE '2026-03-07' AND DATE '2026-09-01'
),
movimento AS (
    SELECT t.data, tr.nome AS transportadora, d.qtd_pedidos, round(d.peso_total_gramas / 1000.0, 2) AS peso_kg
    FROM public.fato_peso_diario d
    JOIN public.dim_tempo t           ON t.sk_tempo = d.sk_tempo
    JOIN public.dim_transportadora tr ON tr.sk_transportadora = d.sk_transportadora
    WHERE t.data BETWEEN DATE '2026-03-07' AND DATE '2026-09-01'
),
aluno AS (
    SELECT data::date AS data, transportadora::text AS transportadora,
           qtd_pedidos::bigint AS qtd_pedidos, peso_kg::numeric AS peso_kg
    FROM chamados.peso_por_dia
),
n AS (
    SELECT (SELECT count(*) FROM grade)                                                      AS esperadas,
           (SELECT count(*) FROM aluno)                                                      AS linhas,
           (SELECT count(*) FROM (SELECT data, transportadora FROM aluno GROUP BY 1, 2 HAVING count(*) > 1) x) AS repetidas,
           (SELECT count(*) FROM grade g WHERE NOT EXISTS (
                SELECT 1 FROM aluno a WHERE a.data = g.data AND a.transportadora = g.transportadora))         AS buracos,
           (SELECT count(*) FROM aluno a WHERE NOT EXISTS (
                SELECT 1 FROM grade g WHERE g.data = a.data AND g.transportadora = a.transportadora))         AS fora,
           (SELECT count(*) FROM aluno a WHERE NOT EXISTS (
                SELECT 1 FROM movimento m WHERE m.data = a.data AND m.transportadora = a.transportadora)
              AND (a.qtd_pedidos IS DISTINCT FROM 0 OR a.peso_kg IS DISTINCT FROM 0))                         AS sem_zero,
           (SELECT count(*) FROM movimento m JOIN aluno a USING (data, transportadora)
              WHERE a.qtd_pedidos IS DISTINCT FROM m.qtd_pedidos OR abs(a.peso_kg - m.peso_kg) > 0.01
                 OR a.peso_kg IS NULL)                                                                         AS mudou
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, buracos = 0,
        CASE WHEN buracos = 0 THEN format('nenhum buraco: todo dia tem uma linha para cada transportadora (%s linhas = 179 dias × 5)', esperadas)
             ELSE format('ainda faltam %s combinações de dia e transportadora (eram %s linhas: 179 dias × 5)', buracos, esperadas) END),
    (2, repetidas = 0 AND fora = 0,
        CASE WHEN repetidas = 0 AND fora = 0 THEN 'nada repetido e nada fora do período (07/03 a 01/09)'
             ELSE format('%s linha(s) repetida(s) e %s fora do período ou com transportadora desconhecida', repetidas, fora) END),
    (3, sem_zero = 0,
        CASE WHEN sem_zero = 0 THEN 'os dias sem caminhão aparecem com zero'
             ELSE format('%s dia(s) sem caminhão sem zero em qtd_pedidos e peso_kg (vazio não é zero)', sem_zero) END),
    (4, mudou = 0,
        CASE WHEN mudou = 0 THEN 'os dias com caminhão continuam com os mesmos números'
             ELSE format('%s dia(s) com caminhão mudaram de número', mudou) END)
) v(i, ok, texto)
ORDER BY v.i;
