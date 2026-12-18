# O modelo era ótimo no teste e erra em produção

**De:** Marta, da Prevenção a Fraude

> A versão 2 do modelo de fraude foi treinada com a view `chamados.treino_fraude`. No
> teste, um sonho: **AUC de 0,99**, e revisando 10% dos pedidos a equipe pegaria **91%**
> das fraudes. Em produção, pega **39%**, menos que a versão 1 (40%). O modelo é o mesmo;
> da versão 1 para a 2, só entraram as colunas novas do aparelho. Alguma coisa nessa
> tabela sabe o que ninguém sabia na hora da compra. Consegue descobrir o quê?

**Está resolvido quando:** toda coluna da view usa só o que se sabia **no momento da compra**, e o resto continua igual: um pedido por linha, as mesmas colunas, o mesmo rótulo e a mesma partição.

## O que você recebeu

* a view `chamados.treino_fraude`, que já está no banco;
* o arquivo **`chamados/p1.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🟡 Pleno: o pedido traz o sintoma, e a causa é sua para descobrir.

1. Leia a consulta em `chamados/p1.sql` com a regra de ouro da etapa 4 na cabeça: para
   cada coluna, de onde vem o número, e quando ele ficou conhecido?
2. Prove a suspeita com dados (`make psql` ou numa célula de notebook): compare a coluna
   suspeita nos pedidos com e sem fraude, ou recalcule-a para um pedido usando só o que
   veio antes dele.
3. Corrija em `chamados/p1.sql` **sem tirar a coluna**: o modelo precisa dela, com o valor
   que existia na hora da compra. Uma taxa sem nada para calcular fica vazia (nula), e não zero.
4. Recrie a view: `make sql f=chamados/p1.sql`
5. Confira: `make conferir c=p1`

Não mexa nas tabelas do DW: o problema está na consulta.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Aula 08 - O que é Overfitting?](https://www.youtube.com/watch?v=Pixx1TFsshg)
- [Aula 16 - Validação Cruzada](https://www.youtube.com/watch?v=5AKkCUHwn64)
<!-- videos:fim -->
