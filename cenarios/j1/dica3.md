**Dica 3: como resolver.** No `WHERE` de fora, fique só com a versão de hoje:
acrescente `AND p.is_atual`. Cuidado com o atalho de pegar a versão do dia da compra
(pelo `sk_pessoa` do pedido): quem mudou depois de comprar receberia o brinde no
endereço velho. Depois: `make sql f=chamados/j1.sql` e `make conferir c=j1`.
