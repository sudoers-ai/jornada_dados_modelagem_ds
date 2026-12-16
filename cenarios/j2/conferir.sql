-- objeto: chamados.clientes_fieis
WITH meses AS (
    SELECT generate_series(DATE '2026-04-01', DATE '2026-09-01', INTERVAL '1 month')::date AS dia
),
certo AS (
    SELECT m.dia,
           (SELECT count(*) FROM (
                SELECT p.id
                FROM public.fato_ciclo_pedido c
                JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
                WHERE c.dt_criado < m.dia
                GROUP BY p.id
                HAVING count(*) >= 3) x) AS clientes
    FROM meses m
),
aluno AS (
    SELECT dia::date AS dia, clientes_com_3_pedidos::bigint AS clientes FROM chamados.clientes_fieis
),
n AS (
    SELECT (SELECT count(*) FROM aluno)                                         AS linhas,
           (SELECT count(*) FROM certo c JOIN aluno a USING (dia))              AS meses_presentes,
           (SELECT string_agg(to_char(c.dia, 'DD/MM'), ', ' ORDER BY c.dia)
              FROM certo c JOIN aluno a USING (dia) WHERE a.clientes IS DISTINCT FROM c.clientes) AS errados,
           (SELECT clientes FROM certo WHERE dia = DATE '2026-07-01')           AS julho_certo,
           (SELECT clientes FROM aluno WHERE dia = DATE '2026-07-01')           AS julho_aluno
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, linhas = 6 AND meses_presentes = 6,
        CASE WHEN linhas = 6 AND meses_presentes = 6 THEN 'uma linha para cada dia 1º, de abril a setembro'
             ELSE format('a view tem %s linhas; eram 6, uma para cada dia 1º de abril a setembro', linhas) END),
    (2, julho_aluno IS NOT DISTINCT FROM julho_certo,
        CASE WHEN julho_aluno IS NOT DISTINCT FROM julho_certo
             THEN format('1º de julho: %s clientes com 3 pedidos ou mais no início do dia', julho_certo)
             ELSE format('1º de julho: a view diz %s, e esse não é o número do início do dia', coalesce(julho_aluno::text, 'nada')) END),
    (3, errados IS NULL,
        CASE WHEN errados IS NULL THEN 'todos os meses batem com o início do dia'
             ELSE format('não batem com o início do dia: %s', errados) END)
) v(i, ok, texto)
ORDER BY v.i;
