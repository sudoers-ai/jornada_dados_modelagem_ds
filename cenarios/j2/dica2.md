**Dica 2: o que está errado.** `pe.dt_criado::date <= m.dia` conta também os pedidos
feitos **durante** o dia 1º, até as 23:59. "Em 1º de julho", no painel, quer dizer no
início do dia, à meia-noite: o mesmo combinado da `analytics.fs_cliente`, que conta os
pedidos feitos **antes** do dia.
