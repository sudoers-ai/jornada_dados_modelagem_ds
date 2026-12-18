-- objeto: chamados.rotulo_fraude
-- objeto: chamados.fraude_semanal
WITH pedidos AS (
    SELECT id_pedido, min(dt_venda) AS dt_venda, bool_or(is_fraude) AS is_fraude
    FROM public.fato_pedidos
    GROUP BY id_pedido
),
prazo AS (
    -- "agora" e a ultima venda do DW; a fraude mais demorada levou "maior" para ser confirmada
    SELECT (SELECT max(dt_venda) FROM pedidos) AS agora,
           (SELECT max(dt_fraude - dt_venda) FROM public.fato_pedidos WHERE is_fraude) AS maior
),
aluno AS (
    SELECT id_pedido::integer AS id_pedido, dt_venda::timestamp AS dt_venda, is_fraude::boolean AS is_fraude
    FROM chamados.rotulo_fraude
),
par AS (
    SELECT p.id_pedido, p.dt_venda, p.is_fraude AS certo, a.is_fraude AS rotulo, a.dt_venda AS dt_aluno,
           p.dt_venda > prazo.agora - prazo.maior   AS pode_mudar,    -- ainda pode virar fraude
           p.dt_venda < prazo.agora::date - 7       AS decidido       -- mais de uma semana: ja nao muda
    FROM pedidos p
    CROSS JOIN prazo
    JOIN aluno a USING (id_pedido)
),
painel AS (
    SELECT semana::date AS semana, pedidos::bigint AS pedidos, pedidos_com_rotulo::bigint AS com_rotulo,
           fraudes::bigint AS fraudes, taxa_fraude_pct::numeric AS taxa
    FROM chamados.fraude_semanal
),
semanas AS (
    -- o painel esperado, a partir da base do proprio aluno
    SELECT date_trunc('week', p.dt_venda)::date AS semana,
           count(*)                              AS pedidos,
           count(a.is_fraude)                    AS com_rotulo,
           count(*) FILTER (WHERE a.is_fraude)   AS fraudes
    FROM pedidos p
    LEFT JOIN aluno a USING (id_pedido)
    GROUP BY 1
),
n AS (
    SELECT (SELECT count(*) FROM aluno)                                            AS linhas,
           (SELECT count(DISTINCT id_pedido) FROM aluno)                           AS distintos,
           (SELECT count(*) FROM pedidos)                                          AS esperados,
           (SELECT count(*) FROM par)                                              AS presentes,
           (SELECT count(*) FROM par WHERE dt_aluno IS DISTINCT FROM dt_venda)     AS dt_mudou,
           (SELECT count(*) FROM par WHERE pode_mudar AND rotulo IS NOT NULL)      AS cedo,
           (SELECT format('o pedido %s, de %s', id_pedido, to_char(dt_venda, 'DD/MM HH24:MI'))
              FROM par WHERE pode_mudar AND rotulo IS NOT NULL
             ORDER BY dt_venda DESC LIMIT 1)                                       AS ex_cedo,
           (SELECT count(*) FROM par WHERE decidido AND rotulo IS DISTINCT FROM certo) AS antigos,
           (SELECT count(*) FROM par WHERE rotulo IS NOT NULL AND rotulo IS DISTINCT FROM certo) AS trocados,
           (SELECT max(dt_venda) FROM par WHERE rotulo IS NOT NULL)                AS ultimo_com,
           (SELECT min(dt_venda) FROM par WHERE rotulo IS NULL)                    AS primeiro_sem,
           (SELECT count(*) FROM painel)                                           AS p_linhas,
           (SELECT count(*) FROM semanas)                                          AS p_esperadas,
           (SELECT count(*) FROM semanas s LEFT JOIN painel p USING (semana)
             WHERE p.pedidos IS DISTINCT FROM s.pedidos)                           AS p_pedidos,
           (SELECT count(*) FROM semanas s LEFT JOIN painel p USING (semana)
             WHERE p.com_rotulo IS DISTINCT FROM s.com_rotulo
                OR p.fraudes IS DISTINCT FROM s.fraudes)                           AS p_contas,
           (SELECT count(*) FROM semanas s LEFT JOIN painel p USING (semana)
             WHERE CASE WHEN s.com_rotulo = 0 THEN p.taxa IS NOT NULL
                        ELSE p.taxa IS NULL
                          OR abs(p.taxa - 100.0 * s.fraudes / s.com_rotulo) > 0.051 END) AS p_taxa,
           (SELECT to_char(s.semana, 'DD/MM') FROM semanas s LEFT JOIN painel p USING (semana)
             WHERE CASE WHEN s.com_rotulo = 0 THEN p.taxa IS NOT NULL
                        ELSE p.taxa IS NULL
                          OR abs(p.taxa - 100.0 * s.fraudes / s.com_rotulo) > 0.051 END
             ORDER BY s.semana DESC LIMIT 1)                                       AS ex_taxa
)
SELECT v.ok, v.texto
FROM n, LATERAL (VALUES
    (1, linhas = esperados AND distintos = esperados AND presentes = esperados AND dt_mudou = 0,
        CASE WHEN linhas = esperados AND distintos = esperados AND presentes = esperados AND dt_mudou = 0
             THEN format('a base tem os %s pedidos, um por linha', esperados)
             ELSE format('a base tem %s linhas para %s pedidos (eram %s, um por linha, com a data da venda): nenhum pedido sai da base',
                         linhas, presentes, esperados) END),
    (2, cedo = 0,
        CASE WHEN cedo = 0 THEN 'nenhum pedido dentro do prazo de confirmação tem rótulo'
             ELSE format('%s pedido(s) dentro do prazo de confirmação já têm rótulo (ex.: %s)', cedo, ex_cedo) END),
    (3, antigos = 0 AND trocados = 0,
        CASE WHEN antigos = 0 AND trocados = 0 THEN 'os outros pedidos continuam com o rótulo do DW'
             WHEN trocados > 0 THEN format('%s pedido(s) com um rótulo diferente do DW: o que já se sabe não muda', trocados)
             ELSE format('%s pedido(s) com mais de uma semana ficaram sem rótulo, e a resposta deles já não muda', antigos) END),
    (4, ultimo_com IS NULL OR primeiro_sem IS NULL OR ultimo_com < primeiro_sem,
        CASE WHEN ultimo_com IS NULL OR primeiro_sem IS NULL OR ultimo_com < primeiro_sem
             THEN 'o corte é um só: antes dele, todo pedido tem rótulo; depois, nenhum'
             ELSE format('o corte não é um só: há pedido sem rótulo de %s e pedido com rótulo de %s',
                         to_char(primeiro_sem, 'DD/MM HH24:MI'), to_char(ultimo_com, 'DD/MM HH24:MI')) END),
    (5, p_linhas = p_esperadas AND p_pedidos = 0,
        CASE WHEN p_linhas = p_esperadas AND p_pedidos = 0
             THEN format('o painel tem as %s semanas, com todos os pedidos de cada uma', p_esperadas)
             ELSE format('o painel tem %s linhas (eram %s semanas) e %s semana(s) com outra contagem de pedidos',
                         p_linhas, p_esperadas, p_pedidos) END),
    (6, p_contas = 0,
        CASE WHEN p_contas = 0 THEN 'pedidos_com_rotulo e fraudes batem com a base'
             ELSE format('%s semana(s) com pedidos_com_rotulo ou fraudes que não batem com a base', p_contas) END),
    (7, p_taxa = 0,
        CASE WHEN p_taxa = 0 THEN 'a taxa de cada semana usa só os pedidos com rótulo, e fica vazia na semana sem nenhum'
             ELSE format('a taxa de %s semana(s) não é a dos pedidos com rótulo (ex.: a semana de %s)', p_taxa, ex_taxa) END)
) v(i, ok, texto)
ORDER BY v.i;
