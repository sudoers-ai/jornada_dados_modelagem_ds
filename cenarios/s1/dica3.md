**Dica 3: como resolver.** Na `rotulo_fraude`, deixe o `is_fraude` nulo para os pedidos
feitos depois de "agora" menos o prazo. "Agora" é a última venda do DW; o prazo é o que
você mediu, com alguma folga, sem passar de uma semana. Anule os dois casos, até a fraude
já confirmada: só as confirmadas inflariam a taxa dos dias recentes. Nenhum pedido sai da
view. No painel, `count(is_fraude)` já ignora os nulos: divida a taxa por ele, com
`NULLIF` para a semana sem nenhum rótulo ficar vazia. Depois: `make sql f=chamados/s1.sql`
e `make conferir c=s1`.
