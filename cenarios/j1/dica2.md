**Dica 2: o que está errado.** A `dim_pessoas` guarda o histórico (SCD tipo 2): cada
mudança de endereço cria uma linha nova, e só uma linha por pessoa vale hoje, a que tem
`is_atual = true`. A consulta pega **todas as versões** de quem comprou.
