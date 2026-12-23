# 1️⃣1️⃣ Conferindo uma consulta feita por IA

> ⬅️ Anterior: [10. Camada de métricas](../10_camada_de_metricas/README.md) · [README principal](../../README.md) · Etapa 11 de 12

| | |
|---|---|
| **Notebook** | `notebooks/11_conferencia_ia.ipynb` |
| **Você constrói** | `analytics.ds_receita_uf` (corrigindo a consulta da IA) |
| **Grão** | 1 linha por **UF** de onde a compra foi feita |
| **A prova** | `make conferir t=ds_receita_uf` |
| **Tempo** | 25 minutos |

## 🎯 Por que esta etapa existe

Pedir SQL a uma IA é parte do dia a dia. Ela devolve uma consulta que **roda** e com
números que **parecem certos** — e é justamente aí que mora o perigo. Nesta etapa você não
escreve do zero: recebe uma consulta de **receita por UF** sugerida por IA, com **um
defeito**, e seu trabalho é **conferir, achar o erro e gravar a versão corrigida**.

O defeito é o mesmo da etapa 2, agora escondido: `fato_pedidos` tem **uma linha por item**,
e a consulta usa `count(*)` como se fosse o número de **pedidos**. A receita escapa (a soma
dos itens é mesmo o total), mas o nº de pedidos fica inflado e o ticket médio despenca.

| Coluna | Na consulta da IA | Correto |
|---|---|---|
| `receita` | `sum(valor_total)` ✅ | igual |
| `qtd_pedidos` | `count(*)` ❌ (conta itens) | `count(DISTINCT id_pedido)` |
| `ticket_medio` | cai junto, pois divide por `count(*)` ❌ | `receita / count(DISTINCT id_pedido)` |

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Texto para SQL usando Inteligência Artificial (LLM)](https://www.youtube.com/watch?v=fPJu9pHw4P8)
- [Aula 01 - Qualidade em Dados](https://www.youtube.com/watch?v=FdxxQfWHMeQ)
<!-- videos:fim -->

## ▶️ Passo a passo

1. Abra **`11_conferencia_ia.ipynb`** no JupyterLab.
2. Leia e rode a **11.1**: a consulta da IA, do jeito que veio.
3. Rode a **11.2**: a conferência **reprova** `qtd_pedidos` e `ticket_medio`.
4. Rode a 11.3 e veja o tamanho do erro: linhas de item × pedidos de verdade.

<!-- teste: make testar-trilha args="--notebook 11" -->
## ✅ A prova

A tabela corrigida passa na conferência:

<!-- rodar: shell -->
```bash
make conferir t=ds_receita_uf
```

```text
  ✅ a tabela existe
  ✅ as 4 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (uf), nenhuma repetida
  ✅ linhas: 10 (esperado 10)
  ✅ conteúdo: as 3 colunas batem com a referência, linha a linha

✅ analytics.ds_receita_uf conferida. Etapa 11 concluída!
```

## ✔️ Confira a etapa 11 e feche a trilha

<!-- rodar: shell -->
```bash
make conferir e=11
```

E o placar completo:

<!-- rodar: shell -->
```bash
make progresso
```

```text
  ██████  6 de 6 etapas com prova concluídas
  🏁 Trilha completa. Siga para os desafios: desafios/desafios.md
```

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `❌ qtd_pedidos` | o defeito da IA: troque `count(*)` por `count(DISTINCT id_pedido)` |
| `❌ ticket_medio` | cai junto; divida a receita por `count(DISTINCT id_pedido)` |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=11` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Sei por que a `receita` batia mesmo com o `count(*)` errado
* [ ] Sei explicar por que código que roda não é prova de que está certo
* [ ] `make conferir t=ds_receita_uf` deu ✅
* [ ] `make progresso` mostra 6 de 6

---

🏁 **Fim da trilha guiada.**

# ➡️ Continue em [desafios/desafios.md](../../desafios/desafios.md)
