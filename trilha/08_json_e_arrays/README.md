# 8️⃣ JSON e arrays: a cesta de cada pedido

> ⬅️ Anterior: [7. O rótulo definido por regra](../07_rotulo_por_regra/README.md) · [README principal](../../README.md) · Etapa 8 de 12

| | |
|---|---|
| **Notebook** | `notebooks/08_json_e_arrays.ipynb` |
| **Você constrói** | `analytics.fs_pedido_cesta` |
| **Grão** | 1 linha por **pedido** |
| **A prova** | `make conferir t=fs_pedido_cesta` |
| **Tempo** | 30 minutos |

## 🎯 Por que esta etapa existe

Toda feature até aqui foi **um número** por linha. Mas um pedido é uma **cesta**: vários
produtos, de várias categorias. Isso não cabe em colunas soltas — cada pedido tem uma
quantidade diferente de itens. Dois tipos do PostgreSQL resolvem isso guardando uma lista
numa célula só:

| Tipo | Para quê | Como se monta |
|---|---|---|
| **array** (`integer[]`, `text[]`) | uma lista de valores do mesmo tipo | `array_agg(x ORDER BY ...)` |
| **JSON** (`jsonb`) | um documento com estrutura (objetos, campos) | `jsonb_agg(jsonb_build_object(...))` |

A regra de ouro é a **ordem**: `array_agg` e `jsonb_agg` só são determinísticos com um
`ORDER BY` dentro. Sem ele, a mesma consulta pode devolver a lista em ordens diferentes, e
a conferência (que compara valor a valor) acusa diferença.

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Dado não estruturado também tem valor](https://www.youtube.com/shorts/xqwtyWzLCPk) — corte rápido
- [NoSQL na Prática | Aula 14 – MongoDB x JSON em banco relacional e casos de uso](https://www.youtube.com/watch?v=39YQ-Wkyuo4)
- [NoSQL na Prática | Aula 15 – MongoDB: JSON, BSON e tipos de dados em bancos de documentos](https://www.youtube.com/watch?v=0W9cr8ClNmU)
<!-- videos:fim -->

## ▶️ Passo a passo

1. Abra **`08_json_e_arrays.ipynb`** no JupyterLab.
2. Rode a 8.1 e veja o pedido 2 espalhado em várias linhas de item.
3. Rode a 8.2 e a 8.3: o array das categorias e o JSON da cesta.
4. Leia e rode a **8.4** (constrói a tabela) e a conferência.
5. Rode a 8.5: procurar dentro do array (`= ANY`) e abrir o JSON de volta
   (`jsonb_array_elements`, `->>`).

<!-- teste: make testar-trilha args="--notebook 08" -->
## ✅ A prova

<!-- rodar: shell -->
```bash
make conferir t=fs_pedido_cesta
```

```text
  ✅ a tabela existe
  ✅ as 7 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (id_pedido), nenhuma repetida
  ✅ linhas: 5.000 (esperado 5.000)
  ✅ conteúdo: as 6 colunas batem com a referência, linha a linha

✅ analytics.fs_pedido_cesta conferida. Etapa 8 concluída!
```

## ✔️ Confira a etapa 8

<!-- rodar: shell -->
```bash
make conferir e=8
```

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `❌ produtos_ids` ou `❌ categorias` | faltou o `ORDER BY` dentro do `array_agg` |
| `❌ itens` | o `jsonb_agg` precisa do mesmo `ORDER BY` dos produtos |
| `❌ tipo ... encontrado` | a coluna tem que ser `integer[]`, `text[]` ou `jsonb` |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=8` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Sei a diferença entre um array e um `jsonb`
* [ ] Sei por que `array_agg` e `jsonb_agg` precisam de `ORDER BY`
* [ ] Sei procurar dentro de um array (`= ANY`) e abrir um JSON (`jsonb_array_elements`)
* [ ] `make conferir t=fs_pedido_cesta` deu ✅

---

➡️ Continue em [9. Coorte e funil](../09_coorte_e_funil/README.md)
