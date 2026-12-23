# 7️⃣ O rótulo definido por regra: a entrega atrasou?

> ⬅️ Anterior: [6. A série temporal do peso transportado](../06_serie_temporal/README.md) · [README principal](../../README.md) · Etapa 7 de 12

| | |
|---|---|
| **Notebook** | `notebooks/07_rotulo_por_regra.ipynb` |
| **Você constrói** | `analytics.ds_entrega` |
| **Grão** | 1 linha por **pedido embarcado** num transporte |
| **A prova** | `make conferir t=ds_entrega` |
| **Tempo** | 30 minutos |

## 🎯 Por que esta etapa existe

Na fraude, o rótulo vinha pronto: alguém confirmou. Muitas vezes ele **não existe** no
banco, e é você que o define a partir de uma regra de negócio. "A entrega atrasou" é um
desses: `atrasou` = foi entregue **depois** da data prevista.

Parece simples, e tem duas armadilhas:

| Armadilha | O que acontece | A solução |
|---|---|---|
| **A coluna pronta** | `fato_entregas.is_atrasada` foi calculada com a hora em que o ETL rodou: para quem ainda está na estrada, ela muda a cada carga | o rótulo só existe para quem **já chegou** |
| **A censura** | dos caminhões recentes, só os rápidos já chegaram: a taxa de atraso parece menor do que é | só julgar saídas com mais de **10 dias**; as recentes ficam com rótulo **nulo** |

E uma feature com o cuidado de sempre: a taxa de atraso da transportadora calculada só
com entregas **concluídas antes** de o caminhão sair.

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Aula 05 - Modelos baseados em regras](https://www.youtube.com/watch?v=_OwnSEzR_6M)
<!-- videos:fim -->

## ▶️ Passo a passo

1. Abra **`07_rotulo_por_regra.ipynb`** no JupyterLab.
2. Rode a seção 7.1 e veja a `is_atrasada` preenchida para entregas que nem chegaram.
3. Rode a 7.2: compare a taxa de atraso dos caminhões que saíram nos últimos 10 dias com a
   dos mais antigos, e a coluna dos que **já passaram do prazo e ainda estão na estrada**.
4. Leia a 7.3, rode a **7.4** (constrói a tabela) e a conferência.
5. Rode a 7.5: com o rótulo honesto, qual transportadora mais atrasa?

<!-- teste: make testar-trilha args="--notebook 07" -->
## ✅ A prova

<!-- rodar: shell -->
```bash
make conferir t=ds_entrega
```

```text
  ✅ a tabela existe
  ✅ as 13 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (id_transporte, id_pedido), nenhuma repetida
  ✅ linhas: 4.599 (esperado 4.599)
  ✅ conteúdo: as 11 colunas batem com a referência, linha a linha

✅ analytics.ds_entrega conferida. Etapa 7 concluída!
```

E o placar completo:

<!-- rodar: shell -->
```bash
make progresso
```

```text
  ██░░░░  2 de 6 etapas com prova concluídas
```

## ✔️ Confira a etapa 7

Feche a etapa com a conferência da trilha. No terminal, na pasta do repositório:

<!-- rodar: shell -->
```bash
make conferir e=7
```

```text
Conferindo a etapa 7 - Rótulo por regra: entregas (trilha/07_rotulo_por_regra/README.md)

  ✅ a tabela existe
  ✅ as 13 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (id_transporte, id_pedido), nenhuma repetida
  ✅ linhas: 4.599 (esperado 4.599)
  ✅ conteúdo: as 11 colunas batem com a referência, linha a linha

✅ Etapa 7 conferida. Roteiro seguinte: trilha/08_json_e_arrays/README.md
```

São as mesmas cinco linhas do `make conferir t=ds_entrega`: o que esta etapa deixa no
ambiente é a tabela, então conferir a etapa é conferir a tabela. O que muda é o
formato, igual em todas as etapas, e a última linha, que diz qual é o roteiro seguinte.

A partir daqui vêm quatro etapas sobre consultas e métricas: JSON e arrays, coorte e
funil, a camada de métricas e a conferência de uma consulta feita por IA.

Saiu algum ❌? Cada um diz o que está diferente e, quando dá, mostra um exemplo e uma
dica. Corrija no notebook, rode a célula de novo e confira outra vez: o comando não mexe
no seu trabalho, então pode ser repetido quantas vezes você quiser. (Quando há ❌, a
última linha é `make: *** [...] Error 1`: é só o `make` avisando que a conferência não
passou.)

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `❌ atrasou` | Nulo para saídas dos últimos 10 dias antes da foto. Nos outros, compare `dt_entrega` com `dt_entrega_prevista` (não use `is_atrasada`) |
| `❌ taxa_atraso_transportadora` | Só entregas com `dt_entrega` **antes** do `dt_saida` deste caminhão |
| `❌ particao` | Veja a regra da partição no contrato (`analytics.dbml`) |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=7` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Sei por que `is_atrasada` não serve como rótulo
* [ ] Sei explicar censura com o exemplo dos caminhões recentes
* [ ] Sei por que a taxa da transportadora só olha entregas anteriores à saída
* [ ] `make conferir t=ds_entrega` deu ✅
* [ ] `make conferir e=7` termina com **✅ Etapa 7 conferida**

---

➡️ Continue em [8. JSON e arrays](../08_json_e_arrays/README.md)
