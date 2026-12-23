# 🔟 A camada de métricas

> ⬅️ Anterior: [9. Coorte e funil](../09_coorte_e_funil/README.md) · [README principal](../../README.md) · Etapa 10 de 12

| | |
|---|---|
| **Notebook** | `notebooks/10_camada_de_metricas.ipynb` |
| **Você constrói** | `analytics.ds_metricas_mes` |
| **Grão** | 1 linha por **mês completo** |
| **A prova** | `make conferir t=ds_metricas_mes` |
| **Tempo** | 25 minutos |

## 🎯 Por que esta etapa existe

Quando cada pessoa calcula "receita do mês" do seu jeito, a reunião vira uma discussão
sobre SQL, não sobre o negócio. A **camada de métricas** dá a cada número **uma definição**,
num lugar só: todo mundo lê a mesma tabela, com as mesmas decisões embutidas.

| Decisão embutida na métrica | Escolha desta tabela |
|---|---|
| pedido cancelado ou devolvido conta? | **não** |
| mês incompleto (março, setembro) entra? | **não** — só meses completos |
| "cliente ativo" é quem está cadastrado ou quem comprou? | quem **comprou** no mês |

A tabela também mostra dois tipos de métrica derivada: o **ticket médio** (receita ÷
pedidos) e a **receita acumulada** (uma janela `sum(...) OVER (ORDER BY mes)`).

## ▶️ Passo a passo

1. Abra **`10_camada_de_metricas.ipynb`** no JupyterLab.
2. Rode a 10.1 e veja quantos pedidos são descartados por mês (cancelados e devolvidos).
3. Leia a 10.2 (métricas derivadas e acumuladas).
4. Rode a **10.3** (constrói a tabela) e a conferência.
5. Rode a 10.4: a mesma tabela responde "qual o crescimento da receita?" com um `LAG`.

<!-- teste: make testar-trilha args="--notebook 10" -->
## ✅ A prova

<!-- rodar: shell -->
```bash
make conferir t=ds_metricas_mes
```

```text
  ✅ a tabela existe
  ✅ as 7 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (mes), nenhuma repetida
  ✅ linhas: 5 (esperado 5)
  ✅ conteúdo: as 6 colunas batem com a referência, linha a linha

✅ analytics.ds_metricas_mes conferida. Etapa 10 concluída!
```

## ✔️ Confira a etapa 10

<!-- rodar: shell -->
```bash
make conferir e=10
```

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `❌ qtd_pedidos` | conte PEDIDOS (`count(DISTINCT id_pedido)`), não linhas |
| `❌ receita` | só pedidos válidos (sem cancelados e devolvidos) |
| `❌ qtd_novos_clientes` | quem teve a **1ª** compra válida naquele mês |
| `❌ receita_acumulada` | `sum(receita) OVER (ORDER BY mes)` |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=10` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Sei por que uma métrica é uma **decisão**, não só um `sum`
* [ ] Sei a diferença entre métrica derivada e acumulada
* [ ] `make conferir t=ds_metricas_mes` deu ✅

---

➡️ Continue em [11. Conferência de consulta por IA](../11_conferencia_ia/README.md)
