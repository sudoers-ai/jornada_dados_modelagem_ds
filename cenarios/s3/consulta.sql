-- ==========================================================================
-- Chamado s3: os testes da chamados.peso_dia (Planejamento de Frete)
--
-- Este arquivo cria a tabela chamados.peso_dia, a foto do incidente
-- (chamados.peso_dia_incidente) e os testes da tabela (a view
-- chamados.testes_peso_dia). Escreva os testes AQUI e rode:
--     make sql f=chamados/s3.sql
-- Depois confira:
--     make conferir c=s3
-- O original fica em cenarios/s3/consulta.sql.
-- ==========================================================================
DROP VIEW IF EXISTS chamados.testes_peso_dia;
DROP TABLE IF EXISTS chamados.peso_dia;
DROP TABLE IF EXISTS chamados.peso_dia_incidente;

-- A tabela de producao: o peso que saiu em cada dia, por transportadora, com zero nos
-- dias sem caminhao. A carga noturna refaz a tabela inteira, a partir da fato_peso_diario.
CREATE TABLE chamados.peso_dia AS
SELECT t.data,
       tr.nome                                              AS transportadora,
       COALESCE(d.qtd_pedidos, 0)                           AS qtd_pedidos,
       round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2)  AS peso_kg
FROM (SELECT min(dt_saida)::date AS inicio, max(dt_saida)::date AS fim FROM public.fato_entregas) p
JOIN public.dim_tempo t ON t.data BETWEEN p.inicio AND p.fim
CROSS JOIN public.dim_transportadora tr
LEFT JOIN public.fato_peso_diario d
       ON d.sk_tempo = t.sk_tempo AND d.sk_transportadora = tr.sk_transportadora
ORDER BY 1, 2;

-- A foto da tabela na noite de 15/08, guardada pela engenharia. As linhas que estavam
-- diferentes das de hoje sao estas tres; as outras eram iguais.
CREATE TABLE chamados.peso_dia_incidente AS
SELECT * FROM chamados.peso_dia WHERE data <= DATE '2026-08-15';
UPDATE chamados.peso_dia_incidente i
SET qtd_pedidos = f.qtd_pedidos, peso_kg = f.peso_kg
FROM (VALUES
    (DATE '2026-08-13', 'Barato Fretes', 10, 455650.00),
    (DATE '2026-08-14', 'Barato Fretes',  7, 314650.00),
    (DATE '2026-08-15', 'Barato Fretes',  5, 181000.00)
) f(data, transportadora, qtd_pedidos, peso_kg)
WHERE i.data = f.data AND i.transportadora = f.transportadora;

-- Os testes da tabela, que rodam depois de toda carga: uma linha por teste, com o
-- numero de linhas com problema em "falhas" (0 = passou). Junte os testes com UNION ALL.
CREATE VIEW chamados.testes_peso_dia AS
SELECT 'a tabela não está vazia'                        AS teste,
       CASE WHEN count(*) = 0 THEN 1 ELSE 0 END::bigint  AS falhas
FROM chamados.peso_dia;
