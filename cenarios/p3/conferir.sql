-- objeto: chamados.previsao_peso
WITH grade AS (
    SELECT t.data, t.dia_semana, tr.nome AS transportadora,
           (d.sk_tempo IS NOT NULL)                                AS saiu_caminhao,
           round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2)     AS peso_kg
    FROM public.dim_tempo t
    CROSS JOIN public.dim_transportadora tr
    LEFT JOIN public.fato_peso_diario d
           ON d.sk_tempo = t.sk_tempo AND d.sk_transportadora = tr.sk_transportadora
    WHERE t.data BETWEEN DATE '2026-03-07' AND DATE '2026-09-01'
),
certo AS (
    -- a media das 4 ultimas ocorrencias do mesmo dia da semana (7, 14, 21 e 28
    -- dias antes), com ZERO nos dias sem caminhao. Sem as 4, fica vazia.
    SELECT g.*,
           (lag(peso_kg, 7)  OVER w + lag(peso_kg, 14) OVER w
          + lag(peso_kg, 21) OVER w + lag(peso_kg, 28) OVER w) / 4 AS previsao_kg
    FROM grade g
    WINDOW w AS (PARTITION BY transportadora ORDER BY data)
),
aluno AS (
    SELECT data::date AS data, dia_semana::integer AS dia_semana, transportadora::text AS transportadora,
           peso_kg::numeric AS peso_kg, previsao_kg::numeric AS previsao_kg
    FROM chamados.previsao_peso
),
par AS (
    SELECT c.data, c.transportadora, c.saiu_caminhao,
           c.previsao_kg AS prev_certa, a.previsao_kg AS prev_aluno,
           c.peso_kg AS peso_certo, a.peso_kg AS peso_aluno,
           (a.dia_semana IS DISTINCT FROM c.dia_semana) AS dia_errado
    FROM certo c
    JOIN aluno a USING (data, transportadora)
),
errada AS (
    SELECT * FROM par
    WHERE (prev_aluno IS NULL) <> (prev_certa IS NULL) OR abs(prev_aluno - prev_certa) > 0.01
),
n AS (
    SELECT (SELECT count(*) FROM grade)                                               AS esperadas,
           (SELECT count(*) FROM aluno)                                               AS linhas,
           (SELECT count(*) FROM (SELECT data, transportadora FROM aluno
                                   GROUP BY 1, 2 HAVING count(*) > 1) x)              AS repetidas,
           (SELECT count(*) FROM grade g WHERE NOT EXISTS (
                SELECT 1 FROM aluno a WHERE a.data = g.data AND a.transportadora = g.transportadora)) AS buracos,
           (SELECT count(*) FROM aluno a WHERE NOT EXISTS (
                SELECT 1 FROM grade g WHERE g.data = a.data AND g.transportadora = a.transportadora)) AS fora,
           (SELECT count(*) FROM par WHERE peso_aluno IS NULL OR abs(peso_aluno - peso_certo) > 0.01
                                        OR dia_errado)                                AS mudou,
           (SELECT count(*) FROM errada)                                              AS erradas,
           (SELECT count(*) FROM errada WHERE prev_certa IS NULL)                     AS cedo,
           (SELECT count(*) FROM par)                                                 AS comparadas,
           (SELECT format('%s em %s', transportadora, to_char(data, 'DD/MM')) FROM errada
             ORDER BY abs(COALESCE(prev_aluno, 0) - COALESCE(prev_certa, 0)) DESC, transportadora, data
             LIMIT 1)                                                                 AS exemplo,
           (SELECT round(avg(prev_aluno), 0) FROM par WHERE prev_certa IS NOT NULL)   AS media_prevista,
           (SELECT round(avg(peso_kg), 0) FROM certo WHERE previsao_kg IS NOT NULL)   AS media_real
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, buracos = 0 AND repetidas = 0 AND fora = 0,
        CASE WHEN buracos = 0 AND repetidas = 0 AND fora = 0
             THEN format('a grade continua completa: uma linha por dia e transportadora (%s linhas = 179 dias × 5)', esperadas)
             ELSE format('a grade mudou: faltam %s combinações de dia e transportadora, %s repetida(s) e %s fora do período (eram %s linhas: 179 dias × 5)',
                         buracos, repetidas, fora, esperadas) END),
    (2, mudou = 0,
        CASE WHEN mudou = 0
             THEN 'o peso de cada dia continua o mesmo (zero nos dias sem caminhão)'
             ELSE format('%s linha(s) mudaram o peso_kg ou o dia_semana, que já estavam certos', mudou) END),
    (3, erradas = 0,
        CASE WHEN erradas = 0
             THEN format('a previsão é a média das 4 últimas ocorrências do mesmo dia da semana (em média %s kg por dia, e saíram %s)',
                         media_prevista, media_real)
             WHEN erradas = cedo
             THEN format('%s linha(s) das 4 primeiras semanas têm previsão: sem as 4 ocorrências anteriores, ela fica vazia', cedo)
             ELSE format('%s de %s linhas com a previsão diferente da média das 4 últimas ocorrências do mesmo dia da semana (por exemplo, %s). Em média, a view prevê %s kg por dia, e saíram %s',
                         erradas, comparadas, exemplo, COALESCE(media_prevista::text, 'nada'), media_real) END)
) v(i, ok, texto)
ORDER BY v.i;
