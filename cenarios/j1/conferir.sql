-- objeto: chamados.lista_campanha
WITH compraram AS (
    SELECT DISTINCT c.id
    FROM public.fato_pedidos f
    JOIN public.dim_pessoas c ON c.sk_pessoa = f.sk_pessoa
    WHERE f.dt_venda >= '2026-08-01' AND f.dt_venda < '2026-09-01'
),
certo AS (
    SELECT a.id AS id_pessoa, a.cidade, a.uf
    FROM public.dim_pessoas a
    WHERE a.is_atual AND a.id IN (SELECT id FROM compraram)
),
aluno AS (
    SELECT id_pessoa, cidade, uf FROM chamados.lista_campanha
),
n AS (
    SELECT (SELECT count(*) FROM aluno)                     AS linhas,
           (SELECT count(DISTINCT id_pessoa) FROM aluno)    AS clientes,
           (SELECT count(*) FROM certo)                     AS esperados,
           (SELECT count(*) FROM certo
             WHERE id_pessoa NOT IN (SELECT id_pessoa FROM aluno WHERE id_pessoa IS NOT NULL)) AS faltam,
           (SELECT count(DISTINCT id_pessoa) FROM aluno
             WHERE id_pessoa IS NULL OR id_pessoa NOT IN (SELECT id_pessoa FROM certo))       AS sobram,
           (SELECT count(DISTINCT a.id_pessoa) FROM aluno a JOIN certo c USING (id_pessoa)
             WHERE a.cidade IS DISTINCT FROM c.cidade OR a.uf IS DISTINCT FROM c.uf)          AS velhos
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, linhas = clientes,
        CASE WHEN linhas = clientes THEN 'uma linha por cliente'
             ELSE format('%s linhas para %s clientes: ainda tem cliente repetido', linhas, clientes) END),
    (2, faltam = 0,
        CASE WHEN faltam = 0 THEN format('ninguém ficou de fora: os %s clientes que compraram em agosto estão na lista', esperados)
             ELSE format('faltam %s dos %s clientes que compraram em agosto', faltam, esperados) END),
    (3, sobram = 0,
        CASE WHEN sobram = 0 THEN 'só entrou quem comprou em agosto'
             ELSE format('%s cliente(s) da lista não compraram em agosto', sobram) END),
    (4, velhos = 0,
        CASE WHEN velhos = 0 THEN 'a cidade e a UF são as de hoje'
             ELSE format('%s cliente(s) com a cidade ou a UF de um endereço antigo', velhos) END)
) v(i, ok, texto)
ORDER BY v.i;
