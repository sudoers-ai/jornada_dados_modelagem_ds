# A carga leva a noite inteira

**De:** Diego, da Engenharia de Dados

> A `chamados.cliente_dia` alimenta os modelos de manhã: uma linha por cliente por dia,
> com o que se sabia dele no início do dia. Toda noite o agendador roda
> `CALL chamados.carga_noturna('<o dia>')`, e a carga apaga a tabela e recalcula tudo,
> desde março. Aqui, no DW de teste, leva menos de um segundo; em produção, com milhões de
> clientes, já passa de 7 horas e cresce todo dia.
> Quero que cada noite calcule **só o que é novo**. Três coisas acontecem de verdade: o
> agendador às vezes falha e fica dias sem rodar; às vezes roda duas vezes na mesma noite;
> e, quando alguém precisa recarregar tudo, esvazia a tabela e chama a carga. Os números
> não podem mudar: os modelos dependem deles.

**Está resolvido quando:** cada noite calcula e grava só os dias que faltam, sem percorrer de novo o histórico e sem regravar os dias que já estavam na tabela; rodar de novo não duplica nada; depois de noites sem rodar, entram todos os dias que faltavam; com a tabela vazia, a carga traz tudo; e, em todos os casos, a tabela fica igual à da carga completa.

## O que você recebeu

* a tabela `chamados.cliente_dia`, carregada até 31/08, e a carga `chamados.carga_noturna`, que já estão no banco;
* o arquivo **`chamados/s2.sql`**, que cria as duas e roda a carga até 31/08. É nele que você trabalha (no JupyterLab: pasta `chamados`, na raiz).

## Como resolver

Este é um chamado 🔴 Sênior: o pedido diz o que precisa acontecer, e o como é decisão sua.

1. Leia a carga em `chamados/s2.sql` e rode a noite de hoje no banco (`make psql`):
   `CALL chamados.carga_noturna('2026-09-01');`
2. Decida como a carga descobre o que falta e como calcula os dias novos com o histórico certo.
3. Reescreva a carga em `chamados/s2.sql`. Mantenha o nome, o parâmetro e a tabela, e
   monte os dias pela `public.dim_tempo`, como a carga original.
4. Recrie: `make sql f=chamados/s2.sql`
5. Teste você mesmo: esvazie a tabela, carregue até um dia, rode as noites seguintes e
   compare com a carga original, que continua em `cenarios/s2/consulta.sql` (rode-a com
   `make sql f=cenarios/s2/consulta.sql` quando quiser a tabela e a carga de volta).
6. Confira: `make conferir c=s2`. A conferência roda a sua carga como o agendador faria,
   numa transação que é desfeita no fim: a sua tabela não muda. Ela também conta quantas
   linhas do DW a noite lê, e compara com a carga do zero.

Não mexa nas tabelas do DW.
