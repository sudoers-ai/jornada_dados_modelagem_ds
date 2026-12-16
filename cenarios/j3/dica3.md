**Dica 3: como resolver.** Monte a grade: `public.dim_tempo` (só o período)
`CROSS JOIN public.dim_transportadora`, e faça `LEFT JOIN` da `fato_peso_diario` nas duas
chaves. Troque os nulos por zero com `COALESCE`. É o que você fez na etapa 6, na
`analytics.ds_peso_dia`. Depois: `make sql f=chamados/j3.sql` e `make conferir c=j3`.
