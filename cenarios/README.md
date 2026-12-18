# 🚨 Os chamados do dia a dia: como são feitos

> ⬅️ [README principal](../README.md)

Para quem mantém o repositório. O aluno usa só os comandos do README.

## Um chamado é uma pasta

| Arquivo | O que é |
|---|---|
| `chamado.md` | o pedido: `# Título`, `**De:** quem pediu`, o que é "resolvido" e o passo a passo |
| `dica1.md` a `dica3.md` | onde olhar, o que está errado, como resolver |
| `consulta.sql` | o problema. O `make cenario` copia para `chamados/<c>.sql` e roda |
| `desfazer.sql` | apaga o que o chamado criou (o `make cenario c=0` usa) |
| `conferir.sql` | devolve linhas `(ok, texto)`; as linhas `-- objeto: schema.nome` dizem o que tem que existir |

E um arquivo comum a todos, o [`guarda.sql`](./guarda.sql): as tabelas do DW não podem mudar
(a foto do DW é fixa, então as contagens também são). O motor fica em `liga/cenarios.py`; o
estado do aluno, em `.cenarios.json` e na pasta `chamados/`, os dois fora do git.

## Os níveis

* **🟢 Júnior:** o pedido diz o que está errado e onde olhar. A conferência aponta o problema.
* **🟡 Pleno:** o pedido traz só o sintoma, e a causa fica escondida (às vezes mais de uma, na
  mesma consulta). A conferência não diz qual coluna nem qual linha da consulta: ela conta
  o que ainda não bate e dá **um exemplo** para o aluno investigar. As dicas fazem o resto:
  a 1ª orienta, a 2ª aponta o lugar e a 3ª quase entrega.
* **🔴 Sênior:** o pedido diz o que precisa acontecer, e o como é decisão do aluno: a
  investigação vem junto com uma decisão de projeto. A conferência roda o trabalho dele em
  vários casos (veja abaixo). As dicas seguem o mesmo molde.

## As regras

* **Nenhum atalho resolve.** O defeito fica numa peça nova (o schema `chamados`), que nem o
  `make gabarito` nem o `make carregar` consertam.
* **Só vale com o chamado aberto:** sem o `make cenario`, o `make conferir c=` reprova.
* **A última linha diz o que falta**, em português: é ela que a Jornada mostra.
* **O repositório não sabe de moedas.** O relógio, o preço das dicas e as moedas são da Jornada.
* **Sem solução aqui:** o repositório é público. As soluções ficam num lugar privado.

## O Sênior: a conferência roda o trabalho do aluno

No 🔴 Sênior, a entrega nem sempre é uma view: no `s2` é uma carga (um `PROCEDURE`), e no
`s3` são testes de dados (uma view com uma linha por teste). Para saber se funcionam, a
conferência precisa **rodar** o trabalho do aluno em vários casos: esvaziar a tabela,
chamar a carga em noites seguidas, estragar a tabela (e até a origem, no DW) e rodar os
testes. Por isso, o `conferir.sql` desses chamados começa com `BEGIN` e **nunca** confirma:
a última linha é o `SELECT` do resultado, e, quando o motor fecha a conexão, o PostgreSQL
desfaz tudo. Os erros do aluno são pegos dentro de funções em `pg_temp` e viram uma linha
❌, com o erro, em vez de derrubar a conferência.

## Testar

```bash
make testar-cenarios            # abre, reprova, pede as 3 dicas e desfaz cada chamado
make testar-cenarios s=PASTA    # e aplica PASTA/j1.sql (...) e confere que passa
```

Se a pasta também tiver soluções erradas ou parciais, com o nome `<c>.errada*.sql`
(`p1.errada1.sql`, `p1.errada2.sql`...), o teste aplica cada uma antes da certa e confere
que a conferência **reprova**: é a prova de que meia solução não fecha o chamado.

O teste guarda e devolve o estado do aluno, e falha se algo fora do schema `chamados` mudar.
