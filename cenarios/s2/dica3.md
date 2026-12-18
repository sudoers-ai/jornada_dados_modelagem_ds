**Dica 3: como resolver.** Guarde em `desde` o primeiro dia que falta,
`COALESCE(max(data) + 1, DATE '2026-03-05')`, e saia se `desde > ate`. A grade vai de
`GREATEST(início do cliente, desde - 30)` até `ate`, para a janela de 30 dias ter de onde
somar; o histórico de antes disso vira uma linha por cliente (quantidade, valor e último
dia dos pedidos), somada ao que as janelas trazem. Grave com `WHERE data >= desde`.
Depois: `make sql f=chamados/s2.sql` e `make conferir c=s2`.
