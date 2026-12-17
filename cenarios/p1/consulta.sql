-- ==========================================================================
-- Chamado p1: a tabela de treino do modelo de fraude (Risco)
--
-- Este arquivo cria a view chamados.treino_fraude. Corrija a consulta AQUI e rode:
--     make sql f=chamados/p1.sql
-- Depois confira:
--     make conferir c=p1
-- O original fica em cenarios/p1/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.treino_fraude;

CREATE VIEW chamados.treino_fraude AS
WITH foto AS (
    -- o dia em que o DW foi fotografado: a referencia de "hoje"
    SELECT max(dt_venda)::date AS dia FROM public.fato_pedidos
),
pedidos AS (
    -- um pedido por linha: os itens agregados antes de juntar
    SELECT f.id_pedido,
           min(f.sk_pessoa)          AS sk_pessoa,
           min(f.dt_venda)           AS dt_venda,
           sum(f.valor_total)        AS valor_total,
           count(*)                  AS qtd_itens,
           min(f.sk_forma_pagamento) AS sk_forma_pagamento,
           min(f.sk_localidade)      AS sk_localidade,
           min(f.sk_dispositivo)     AS sk_dispositivo,
           bool_or(f.is_fraude)      AS is_fraude
    FROM public.fato_pedidos f
    GROUP BY f.id_pedido
),
aparelho AS (
    -- o historico de cada aparelho (novo: entrou na versao 2 do modelo)
    SELECT sk_dispositivo,
           round(avg(CASE WHEN is_fraude THEN 1.0 ELSE 0 END), 3) AS taxa_fraude
    FROM pedidos
    GROUP BY sk_dispositivo
)
SELECT pd.id_pedido,
       pe.id                                    AS id_pessoa,
       pd.dt_venda,
       pd.valor_total,
       pd.qtd_itens::integer                    AS qtd_itens,
       fp.forma                                 AS forma_pagamento,
       extract(hour FROM pd.dt_venda)::integer  AS hora_venda,
       NOT l.is_area_atendida                   AS is_fora_da_area,
       -- o aparelho (novas: entraram na versao 2 do modelo)
       (SELECT count(*)
          FROM pedidos x
         WHERE x.sk_dispositivo = pd.sk_dispositivo
           AND x.dt_venda < pd.dt_venda)::integer AS qtd_pedidos_aparelho,
       (SELECT count(DISTINCT xp.id)
          FROM pedidos x
          JOIN public.dim_pessoas xp ON xp.sk_pessoa = x.sk_pessoa
         WHERE x.sk_dispositivo = pd.sk_dispositivo
           AND x.dt_venda < pd.dt_venda
           AND xp.id <> pe.id)::integer         AS qtd_outras_contas_aparelho,
       a.taxa_fraude                            AS taxa_fraude_aparelho,
       -- o rotulo, so quando ja esta maduro (7 dias), e a divisao temporal
       CASE WHEN pd.dt_venda < foto.dia - 7 THEN pd.is_fraude END AS is_fraude,
       CASE WHEN pd.dt_venda < foto.dia - 60 THEN 'treino'
            WHEN pd.dt_venda < foto.dia - 7  THEN 'teste'
            ELSE 'sem_rotulo' END               AS particao
FROM pedidos pd
CROSS JOIN foto
JOIN public.dim_pessoas pe         ON pe.sk_pessoa = pd.sk_pessoa
JOIN public.dim_forma_pagamento fp ON fp.sk_forma_pagamento = pd.sk_forma_pagamento
JOIN public.dim_localidade l       ON l.sk_localidade = pd.sk_localidade
JOIN aparelho a                    ON a.sk_dispositivo = pd.sk_dispositivo
ORDER BY pd.id_pedido;
