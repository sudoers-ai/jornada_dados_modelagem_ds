**Dica 3: como resolver.** Calcule a previsão sobre a `serie`, que já tem todos os dias,
com zero nos dias sem caminhão (a grade da etapa 6 e do j3). Com a série completa, as 4
últimas ocorrências do mesmo dia da semana são exatamente 7, 14, 21 e 28 dias antes: dá
para trocar só a fonte da subconsulta, ou usar `lag` numa janela por transportadora.
Mantenha a previsão vazia enquanto não há as 4. Depois: `make sql f=chamados/p3.sql` e
`make conferir c=p3`.
