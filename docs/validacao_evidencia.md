# 🔎 Guia de validação por evidências

> ⬅️ [README principal](../README.md)

"Rodou sem erro" não é evidência. Evidência é um **resultado que você
consegue mostrar** e que só existe se a etapa deu certo. Este guia diz, para
cada etapa, qual é esse resultado e como obtê-lo.

Regra geral: nesta disciplina toda etapa tem um **comando de prova** que
termina com ✅ ou diz o que falta.

| Etapa | Comando de prova | Evidência de sucesso |
|---|---|---|
| 0 | `make status` | `serviços  2 de 2 prontos` |
| 2 | `make avaliar t=legado` | AUC 0,986 no notebook e 0,627 em produção |
| 3 | `make conferir t=fs_cliente` | `✅ analytics.fs_cliente conferida` |
| 4 | `make conferir t=ds_pedido_fraude` | `✅ analytics.ds_pedido_fraude conferida` |
| 4 | `make avaliar t=fraude` | `✅ Notebook e produção concordam` |
| 5 | `make conferir t=ds_cliente_mes` | `✅ analytics.ds_cliente_mes conferida` |
| 6 | `make conferir t=ds_peso_dia` | `✅ analytics.ds_peso_dia conferida` |
| 7 | `make conferir t=ds_entrega` | `✅ analytics.ds_entrega conferida` |
| fim | `make progresso` | `6 de 6 etapas com prova concluídas` |

## Conferência automática da trilha

Além dos comandos de prova acima, dois atalhos juntam tudo num lugar só. Eles
olham o estado do ambiente e não mexem no seu trabalho:

```bash
make status          # os serviços e o resumo de cada etapa (onde eu parei?)
make conferir e=4    # uma etapa, item por item, de 0 a 11 (fiz certo?)
```

| Etapa | `make conferir` | O que ele olha | Evidência de sucesso |
|---|---|---|---|
| 0 | `e=0` | containers, DW carregado, JupyterLab, notebooks na pasta | `✅ Etapa 0 conferida` |
| 1 | `e=1` | o DW inteiro e o notebook 01 salvo com as células rodadas | `✅ Etapa 1 conferida` |
| 2 | `e=2` | `legado.dataset_fraude` salvo pelo notebook herdado | `✅ Etapa 2 conferida` |
| 3 a 7 | `e=3` ... `e=7` | a tabela da etapa, com a mesma conferência do `make conferir t=<tabela>` | `✅ Etapa N conferida` |

O `make conferir e=N` olha o **rastro** que a etapa deixa: a tabela construída,
o dataset salvo, o notebook rodado. Ele não substitui o que só você consegue
provar. Na etapa 1, saber dizer o grão de cada fato; na 2, a queda do AUC e
os sete erros (`make avaliar t=legado`); na 4, a prova de fogo
(`make avaliar t=fraude`). Essas três continuam sendo com você.

---

## 0) Ambiente

```bash
make status
```

A primeira linha tem que dizer `serviços  2 de 2 prontos`, com as duas
bolinhas verdes.

```bash
make conferir e=0
```

Termina com `✅ Etapa 0 conferida`: os dois serviços prontos, o DW carregado,
o JupyterLab respondendo e os sete notebooks na pasta. Evidência complementar:
http://localhost:8899 abre o JupyterLab na pasta `notebooks`.

## 1) O DW

`make conferir e=1` confere que o DW está inteiro e que o notebook 01 foi
rodado e salvo. O conteúdo não tem prova automática: a evidência é você
conseguir responder, sem olhar,
qual o grão de cada fato e por que a `dim_pessoas` tem 578 linhas para 500
pessoas.

## 2) O notebook herdado

```bash
make avaliar t=legado
```

A queda de 36 pontos de AUC entre "no notebook" e "em produção", e as três
colunas listadas como "colunas que NÃO tinham este valor no momento da
compra". O ❌ no fim é o resultado esperado.

## 3) a 7) As tabelas

```bash
make conferir t=<tabela>
```

Cinco linhas com ✅: a tabela existe, as colunas e os tipos estão certos, o
grão não tem repetição, o número de linhas bate e o conteúdo bate **linha a
linha** com a referência. A referência é construída a partir do contrato
(`modelagem/dbml/analytics.dbml`) toda vez que você confere.

| Tabela | Linhas |
|---|---|
| `fs_cliente` | 90.500 |
| `ds_pedido_fraude` | 5.000 |
| `ds_cliente_mes` | 2.500 |
| `ds_peso_dia` | 895 |
| `ds_entrega` | 4.599 |

## 4) A prova de fogo

```bash
make avaliar t=fraude
```

As duas linhas, "no notebook" e "em produção", com o **mesmo** AUC (0,942) e a
mensagem `✅ Notebook e produção concordam`.

---

## Para entregar

Um bom relatório de evidências tem, para cada etapa:

1. o comando de prova e a saída dele;
2. uma frase dizendo **o que aquela saída prova**;
3. (opcional) um *print* do notebook.

A frase do item 2 é o que diferencia quem executou de quem entendeu. Na
etapa 4, por exemplo: "o AUC do notebook é igual ao de produção porque a
tabela só usa o que existia no momento da compra".
