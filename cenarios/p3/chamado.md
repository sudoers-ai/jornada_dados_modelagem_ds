# A previsão de peso está quase no dobro do que sai

**De:** Fernanda, do Planejamento de Frete

> Reservamos caminhão pela previsão da view `chamados.previsao_peso`: para cada dia e
> transportadora, a média do peso das **4 últimas vezes em que foi o mesmo dia da semana**.
> Para a segunda-feira 03/08, por exemplo, a média das segundas 06/07, 13/07, 20/07 e
> 27/07. Só que sobra caminhão toda semana. Em julho, a Barato Fretes levou **226 kg por
> dia**, em média, e a previsão dela no mês ficou em **493 kg por dia**. As outras estão
> iguais: a previsão vem quase no dobro. O peso de cada dia, na view, está certo.

**Está resolvido quando:** a `previsao_kg` de cada dia é a média do peso das 4 semanas anteriores no mesmo dia da semana, da mesma transportadora, e fica vazia nas 4 primeiras semanas (07/03 a 03/04), quando ainda não há as 4. O resto da view continua igual.

## O que você recebeu

* a view `chamados.previsao_peso`, que já está no banco;
* o arquivo **`chamados/p3.sql`**, que cria essa view. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🟡 Pleno: o pedido traz o sintoma, e a causa é sua para descobrir.

1. Veja o tamanho do problema no banco (`make psql` ou numa célula de notebook):
   `SELECT transportadora, round(avg(peso_kg)) AS saiu, round(avg(previsao_kg)) AS previsto FROM chamados.previsao_peso GROUP BY 1;`
2. Faça a conta da Fernanda na mão para um dia e compare com a `previsao_kg`. Depois
   descubra de onde vêm os números que a consulta usou.
3. Corrija a consulta em `chamados/p3.sql` e salve.
4. Recrie a view: `make sql f=chamados/p3.sql`
5. Confira: `make conferir c=p3`

Não mexa nas tabelas do DW: o problema está na consulta.
