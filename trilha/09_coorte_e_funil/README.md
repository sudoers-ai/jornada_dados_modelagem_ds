# 9️⃣ Coorte e funil

> ⬅️ Anterior: [8. JSON e arrays](../08_json_e_arrays/README.md) · [README principal](../../README.md) · Etapa 9 de 12

| | |
|---|---|
| **Notebook** | `notebooks/09_coorte_e_funil.ipynb` |
| **Você constrói** | `analytics.ds_coorte` |
| **Grão** | 1 linha por **coorte por mês de atividade** (`mes_offset`) |
| **A prova** | `make conferir t=ds_coorte` |
| **Tempo** | 30 minutos |

## 🎯 Por que esta etapa existe

Duas perguntas de negócio, o mesmo formato:

* **Funil:** de 100 pedidos criados, quantos chegam a pago, enviado, entregue?
* **Coorte:** dos clientes que entraram em abril, quantos voltaram em maio, junho, julho?

As duas agrupam por uma **origem** e medem o que sobra. O funil olha o pedido **ao longo
das etapas**; a coorte olha o cliente **ao longo dos meses**. Você vê o funil e constrói a
**matriz de coorte**, a tabela clássica de retenção.

A armadilha é a mesma da etapa 5: o mês em que ninguém da coorte voltou **também é uma
linha**. Sem a **grade** (coorte × mês a partir dela), esse mês some e a retenção parece
maior do que é.

## ▶️ Passo a passo

1. Abra **`09_coorte_e_funil.ipynb`** no JupyterLab.
2. Rode a 9.1 e veja o funil: criados → pagos → enviados → entregues.
3. Rode a 9.2: a coorte de cada cliente (o mês da 1ª compra válida), só meses completos.
4. Leia a 9.3 (a grade da retenção), rode a **9.4** (constrói a tabela) e a conferência.
5. Rode a 9.5: a tabela vira uma matriz coorte × `mes_offset`.

<!-- teste: make testar-trilha args="--notebook 09" -->
## ✅ A prova

<!-- rodar: shell -->
```bash
make conferir t=ds_coorte
```

```text
  ✅ a tabela existe
  ✅ as 5 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (coorte_mes, mes_offset), nenhuma repetida
  ✅ linhas: 15 (esperado 15)
  ✅ conteúdo: as 3 colunas batem com a referência, linha a linha

✅ analytics.ds_coorte conferida. Etapa 9 concluída!
```

## ✔️ Confira a etapa 9

<!-- rodar: shell -->
```bash
make conferir e=9
```

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `❌ linhas` menos que 15 | faltou a **grade**: use um `JOIN` entre as coortes e os meses, não só os meses com recompra |
| `❌ qtd_ativos` | conte clientes **distintos** da coorte (`count(DISTINCT id_pessoa)`) |
| `❌ taxa_retencao` | `qtd_ativos / qtd_clientes`; `0` nos meses sem recompra, não nulo |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=9` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Sei a diferença entre funil (etapas) e coorte (tempo)
* [ ] Sei por que a diagonal (`mes_offset = 0`) é sempre `1.000`
* [ ] Sei por que a grade é necessária para não superestimar a retenção
* [ ] `make conferir t=ds_coorte` deu ✅

---

➡️ Continue em [10. Camada de métricas](../10_camada_de_metricas/README.md)
