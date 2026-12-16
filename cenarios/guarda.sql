-- Os dados do DW que os chamados usam nao podem mudar: o chamado se resolve
-- na consulta. A foto do DW e fixa (2026-09-01), entao as contagens sao sempre estas.
SELECT n = esperado,
       CASE WHEN n = esperado THEN format('public.%s intacta', tabela)
            ELSE format('public.%s tem %s linhas, e o DW carregado tem %s (para voltar: make carregar args=--limpar)', tabela, n, esperado)
       END
FROM (VALUES
    ('dim_pessoas',        (SELECT count(*) FROM public.dim_pessoas),         578),
    ('dim_tempo',          (SELECT count(*) FROM public.dim_tempo),           730),
    ('dim_transportadora', (SELECT count(*) FROM public.dim_transportadora),    5),
    ('fato_pedidos',       (SELECT count(*) FROM public.fato_pedidos),      14976),
    ('fato_ciclo_pedido',  (SELECT count(*) FROM public.fato_ciclo_pedido),  5000),
    ('fato_peso_diario',   (SELECT count(*) FROM public.fato_peso_diario),    490),
    ('fato_entregas',      (SELECT count(*) FROM public.fato_entregas),      4599)
) v(tabela, n, esperado);
