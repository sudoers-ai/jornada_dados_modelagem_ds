-- ==========================================================================
-- Chamado j1: a lista da campanha de agosto (Marketing)
--
-- Este arquivo cria a view chamados.lista_campanha. Corrija a consulta AQUI e rode:
--     make sql f=chamados/j1.sql
-- Depois confira:
--     make conferir c=j1
-- O original fica em cenarios/j1/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.lista_campanha;

CREATE VIEW chamados.lista_campanha AS
SELECT p.id     AS id_pessoa,
       p.nome,
       p.cidade,
       p.uf
FROM public.dim_pessoas p
WHERE p.id IN (
    -- quem comprou em agosto de 2026
    SELECT c.id
    FROM public.fato_pedidos f
    JOIN public.dim_pessoas c ON c.sk_pessoa = f.sk_pessoa
    WHERE f.dt_venda >= '2026-08-01' AND f.dt_venda < '2026-09-01'
)
ORDER BY p.nome;
