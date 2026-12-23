# 5️⃣ O painel cliente × mês

> ⬅️ Anterior: [4. A tabela de treino do antifraude](../04_tabela_de_treino/README.md) · [README principal](../../README.md) · Etapa 5 de 12

| | |
|---|---|
| **Notebook** | `notebooks/05_painel.ipynb` |
| **Você constrói** | `analytics.ds_cliente_mes` |
| **Grão** | 1 linha por **cliente por mês completo**, inclusive os meses sem compra |
| **A prova** | `make conferir t=ds_cliente_mes` |
| **Tempo** | 30 minutos |

## 🎯 Por que esta etapa existe

O time de CRM quer prever **quem vai comprar no mês que vem**, para agir antes de o
cliente sumir. Para isso precisa de um **painel** (*panel data*): cada cliente, em cada
mês, com o rótulo `comprou_mes_seguinte`.

A armadilha desta etapa é a mais comum de todas: **o mês em que o cliente não comprou
também é um dado.** Um `GROUP BY cliente, mês` só cria linha para os meses **com**
compra. O cliente que sumiu — exatamente quem o CRM quer encontrar — desaparece da
tabela.

| Problema da tabela ingênua | Solução |
|---|---|
| faltam os meses sem compra | a **grade**: todo cliente × todo mês, com `LEFT JOIN` e `0` |
| o `LEAD` pega o próximo mês **com compra**, não o mês seguinte | com a grade, a próxima linha é o próximo mês do calendário |
| março e setembro estão pela metade | só **meses completos** (abril a agosto) |
| o último mês não tem "seguinte" | rótulo **nulo** em agosto |

<!-- videos:inicio -->
## 🎬 Vídeos desta etapa

- [Relatórios ou Dashboards  A Verdade Sobre Dados!](https://www.youtube.com/shorts/Ps6pYTzwkXc) — corte rápido
- [Data Modeling 10 - Fazendo Dashboards Analíticos](https://www.youtube.com/watch?v=pW93kToeiUE)
<!-- videos:fim -->

## ▶️ Passo a passo

1. Abra **`05_painel.ipynb`** no JupyterLab.
2. Rode a seção 5.1 e veja o cliente 10 na tabela ingênua: ele comprou em maio e só
   voltou em agosto. Para a tabela ingênua, o "mês seguinte" de maio é agosto.
3. Rode as seções 5.2 e 5.3. Antes de construir, a 5.3 calcula o tamanho esperado:
   500 clientes × 5 meses = **2.500 linhas**.
4. Na seção **5.4**, leia o SQL (repare nas duas regras de negócio: cancelados e
   devolvidos não contam; a janela de 3 meses só olha para trás) e rode.
5. Rode a conferência e a seção 5.5, que usa o painel.

<!-- teste: make testar-trilha args="--notebook 05" -->
## ✅ A prova

<!-- rodar: shell -->
```bash
make conferir t=ds_cliente_mes
```

```text
  ✅ a tabela existe
  ✅ as 7 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (id_pessoa, mes), nenhuma repetida
  ✅ linhas: 2.500 (esperado 2.500)
  ✅ conteúdo: as 5 colunas batem com a referência, linha a linha

✅ analytics.ds_cliente_mes conferida. Etapa 5 concluída!
```

## ✔️ Confira a etapa 5

Feche a etapa com a conferência da trilha. No terminal, na pasta do repositório:

<!-- rodar: shell -->
```bash
make conferir e=5
```

```text
Conferindo a etapa 5 - Painel cliente × mês (trilha/05_painel/README.md)

  ✅ a tabela existe
  ✅ as 7 colunas do modelo estão lá, com os tipos certos
  ✅ grão: 1 linha por (id_pessoa, mes), nenhuma repetida
  ✅ linhas: 2.500 (esperado 2.500)
  ✅ conteúdo: as 5 colunas batem com a referência, linha a linha

✅ Etapa 5 conferida. Roteiro seguinte: trilha/06_serie_temporal/README.md
```

São as mesmas cinco linhas do `make conferir t=ds_cliente_mes`: o que esta etapa deixa no
ambiente é a tabela, então conferir a etapa é conferir a tabela. O que muda é o
formato, igual em todas as etapas, e a última linha, que diz qual é o roteiro seguinte.

Saiu algum ❌? Cada um diz o que está diferente e, quando dá, mostra um exemplo e uma
dica. Corrija no notebook, rode a célula de novo e confira outra vez: o comando não mexe
no seu trabalho, então pode ser repetido quantas vezes você quiser. (Quando há ❌, a
última linha é `make: *** [...] Error 1`: é só o `make` avisando que a conferência não
passou.)

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| `linhas:` abaixo de 2.500 | Faltam os meses sem compra: a tabela partiu das compras, e não da grade |
| `linhas: 3.000` ou mais | Entraram março ou setembro, que estão incompletos |
| `❌ comprou_mes_seguinte` | O `LEAD` tem que rodar **na grade completa**; e agosto fica nulo |
| `❌ qtd_pedidos` | Cancelados e devolvidos não contam; mês sem compra é `0`, não nulo |

🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=5` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

## ✅ Antes de seguir

* [ ] Vi a tabela ingênua perder os meses sem compra
* [ ] Sei por que o `LEAD` só funciona com a grade completa
* [ ] Sei por que se usam só meses completos
* [ ] `make conferir t=ds_cliente_mes` deu ✅
* [ ] `make conferir e=5` termina com **✅ Etapa 5 conferida**

---

# ➡️ Continue em [trilha/06_serie_temporal/README.md](../06_serie_temporal/README.md)
