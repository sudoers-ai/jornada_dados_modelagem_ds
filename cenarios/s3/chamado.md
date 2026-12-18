# A tabela ficou errada por 3 dias, e ninguém viu

**De:** Paulo, da Logística

> De 13 a 15/08, a `chamados.peso_dia` (o peso que saiu em cada dia, por transportadora,
> que a carga refaz toda noite) mostrou a Barato Fretes com centenas de toneladas por dia.
> A reserva de caminhões leu a tabela e reservou frota como se fosse Natal. Ninguém viu:
> só descobrimos no dia 16, com a fatura. A engenharia achou o erro na origem, a
> `fato_peso_diario`, corrigiu lá e recarregou. A foto da tabela naquela noite ficou em
> `chamados.peso_dia_incidente`. Quero que isso nunca mais passe calado:
> **testes que rodem depois de toda carga** e acusem o problema antes de alguém usar a
> tabela. Este problema e os outros jeitos comuns de uma carga diária dar errado.

**Está resolvido quando:** os testes da view `chamados.testes_peso_dia` passam (zero falhas) na tabela certa de qualquer noite e acusam (alguma falha) quando a tabela vem errada: no mesmo defeito do incidente e nos outros estragos que a conferência provoca.

## O que você recebeu

* a tabela `chamados.peso_dia`, certa, como a carga de hoje deixou, e a `chamados.peso_dia_incidente`, a foto da noite de 15/08;
* a view `chamados.testes_peso_dia`, com um teste só (a tabela não está vazia), que não pega nada;
* o arquivo **`chamados/s3.sql`**, que cria as três. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🔴 Sênior: o pedido diz o que precisa acontecer, e o como é decisão sua.

1. Descubra o que estava errado na foto do incidente (`make psql` ou numa célula de notebook).
2. Escreva os testes na view `chamados.testes_peso_dia`, em `chamados/s3.sql`: cada teste é
   uma linha, com o nome (`teste`) e o número de linhas com problema (`falhas`, 0 quando
   passa). Junte os testes com `UNION ALL`.
3. Recrie: `make sql f=chamados/s3.sql`, e veja: `SELECT * FROM chamados.testes_peso_dia;`
4. Teste os seus testes: no `make psql`, estrague a tabela de propósito dentro de
   `BEGIN;` ... `ROLLBACK;` e veja se eles acusam.
5. Confira: `make conferir c=s3`. A conferência recarrega a tabela, estraga de vários jeitos,
   roda os seus testes em cada um e desfaz tudo no fim.

Os testes rodam toda noite, e a tabela cresce um dia por noite. Não mexa nas tabelas do DW.

<!-- videos:inicio -->
## 💡 Dica de apoio (grátis)

Esta dica é grátis: o material explica o conceito por trás do chamado, não a resposta.

- [Aula 01 - Qualidade em Dados](https://www.youtube.com/watch?v=FdxxQfWHMeQ)
<!-- videos:fim -->
