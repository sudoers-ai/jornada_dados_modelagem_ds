# 1️⃣ Conhecer o Data Warehouse

> ⬅️ [README principal](../../README.md) · Etapa 1 de 12

| | |
|---|---|
| **Notebook** | `notebooks/01_conhecer_o_dw.ipynb` |
| **Você constrói** | nada: esta etapa é de leitura |
| **Tempo** | 20 minutos |

## 🎯 Por que esta etapa existe

Você recebeu um Data Warehouse pronto, em *star schema*. Ele foi desenhado para
responder perguntas de negócio ("quanto vendemos por UF?"), não para treinar modelos.
Antes de tirar uma única feature dele, você precisa saber três coisas sobre ele — e
cada uma é uma armadilha que aparece de novo na etapa 2:

1. **O grão de cada fato.** A `fato_pedidos` tem uma linha por **item**, não por pedido.
2. **O DW guarda o passado.** A `dim_pessoas` tem uma versão por endereço da pessoa
   (SCD tipo 2): juntar pelo `id` multiplica linhas.
3. **O rótulo chega atrasado.** A fraude é confirmada dias depois da compra
   (`dt_fraude`): os pedidos mais recentes parecem "limpos" sem ser.

![O DW recebido](../../modelagem/img/dw_recebido.svg)

O desenho completo, com a explicação de cada coluna, está em
[`modelagem/dbml/dw_recebido.dbml`](../../modelagem/dbml/dw_recebido.dbml).

<!-- videos:inicio -->
## 🎬 Vídeos e artigos desta etapa

- [Modelagem Dimensional  Contexto e Evolução dos Dados](https://www.youtube.com/shorts/Pa35qsl8qfw) — corte rápido
- [Data Modeling 05 - Avançando para uma modelagem dimensional](https://www.youtube.com/watch?v=DZi_7rLBguk)
- [Data Modeling 06 - Construindo meu Data Warehouse (DW)](https://www.youtube.com/watch?v=7iB8tvWbVpw)
- [Aula 03 - Diferenças entre BI e Data Science](https://www.youtube.com/watch?v=hjhMhx9cqEM)
- [Aula 07 - Metodologia CRISP-DM](https://www.youtube.com/watch?v=lYmb30gK3DU)
- [Data Modeling 03 - Entendendo o transacional e suas limitações na modelagem analítica](https://www.youtube.com/watch?v=5o1Dxz91rKY)
- [A importância da modelagem](https://medium.com/@aquino.vale/a-import%C3%A2ncia-da-modelagem-359a7df80d80) — artigo
- [Why a Data Mart?](https://medium.com/@aquino.vale/why-a-data-mart-9fc79c5e6d60) — artigo
<!-- videos:fim -->

## ▶️ Passo a passo

### 1. Confira que o ambiente está no ar

No terminal (no Windows, o do **Ubuntu**), dentro da pasta do repositório:

<!-- rodar: shell -->
```bash
make status
```

```text
  serviços  2 de 2 prontos
   ● postgres   ● jupyter

  0 ambiente          ✅ DW carregado (5.000 pedidos)   ✅ JupyterLab responde
  1 conhecer o DW     ⬜ notebook 01 rodado
  2 notebook herdado  ⬜ dataset do notebook herdado salvo
  3 feature table     ⬜ analytics.fs_cliente
  4 tabela de treino  ⬜ analytics.ds_pedido_fraude
  5 painel            ⬜ analytics.ds_cliente_mes
  6 série temporal    ⬜ analytics.ds_peso_dia
  7 rótulo por regra  ⬜ analytics.ds_entrega
  8 JSON e arrays     ⬜ analytics.fs_pedido_cesta
  9 coorte e funil    ⬜ analytics.ds_coorte
  10 camada de métricas  ⬜ analytics.ds_metricas_mes
  11 conferência IA    ⬜ analytics.ds_receita_uf

  ➡️  Continue na etapa 1 - Conhecer o DW
     roteiro:  trilha/01_conhecer_o_dw/README.md
     notebook: 01_conhecer_o_dw.ipynb   (no JupyterLab: http://localhost:8899)
  O detalhe de uma etapa, item por item: make conferir e=1   (de 0 a 11)
```

A primeira linha tem que dizer `2 de 2 prontos`, com as duas bolinhas verdes. Se não
disser: `make subir`. As linhas numeradas são as etapas da trilha (⬜ é o que ainda não
foi feito) e a linha com ➡️ diz por onde continuar: agora, por esta etapa.

### 2. Abra o notebook

No navegador, abra **http://localhost:8899**. Na barra da esquerda, dê dois cliques em
**`01_conhecer_o_dw.ipynb`**.

### 3. Rode as células, em ordem

Clique na primeira célula de código e aperte **`Shift + Enter`**: a célula roda e o
cursor desce para a próxima. Repita até o fim, **lendo o texto entre as células** — é
ali que está o conteúdo da aula.

> 💡 Atalho: menu **Run → Run All Cells** roda tudo de uma vez. Use só depois de ter lido
> o notebook pelo menos uma vez.

O que você deve ver pelo caminho:

| Seção | O que observar |
|---|---|
| 1.1 | 5.000 pedidos e quase 15 mil linhas na `fato_pedidos` |
| 1.2 | o Ravi Rios (`id = 7`) com **duas** linhas na `dim_pessoas` |
| 1.3 | a última venda em **2026-09-01**: é o "hoje" do DW |
| 1.4 | um gráfico em que a última semana tem muito menos fraude que as outras |
| 1.5 | o seu placar, com tudo ainda em ⏳ |

## ✅ Como saber que deu certo

Não há tabela para conferir nesta etapa. Você terminou quando consegue responder, sem
olhar:

* Qual o grão da `fato_pedidos`? E da `fato_ciclo_pedido`?
* Por que `JOIN dim_pessoas USING (id)` pode duplicar linhas?
* Por que a fraude da última semana parece menor?

<!-- teste: make testar-trilha args="--notebook 01" -->
## ✔️ Confira a etapa 1

Toda etapa da trilha termina com o mesmo comando: `make conferir e=N`, em que `N` é o
número da etapa. Antes, **salve o notebook** no JupyterLab (`Ctrl + S`): a conferência lê
o arquivo salvo.

No terminal, na pasta do repositório:

<!-- rodar: shell -->
```bash
make conferir e=1
```

```text
Conferindo a etapa 1 - Conhecer o DW (trilha/01_conhecer_o_dw/README.md)

  ✅ Data Warehouse carregado: as 11 tabelas do modelo (7 dimensões e 4 fatos), 5.000 pedidos, de 2026-03-05 a 2026-09-01
  ✅ notebook 01_conhecer_o_dw.ipynb rodado: as 10 células de código têm saída

  Esta etapa é de leitura: você não constrói nenhuma tabela, então não há prova automática.
  O que foi conferido acima é que o DW está inteiro e que o notebook foi rodado. O resto é
  com você: as perguntas de "✅ Como saber que deu certo", no roteiro.

✅ Etapa 1 conferida. Roteiro seguinte: trilha/02_notebook_herdado/README.md
```

O que cada linha quer dizer:

* **Data Warehouse carregado** — o DW que você acabou de explorar está inteiro;
* **notebook rodado** — todas as células de código do notebook 01 têm saída. Se você
  rodou só uma parte, ou rodou e não salvou, esta linha vem como ⚠️: é um lembrete, não
  um erro. Rode até o fim, salve com `Ctrl + S` e confira de novo.

Como esta etapa é de leitura, não há tabela para conferir: o que vale são as três
perguntas logo acima.

## 🆘 Se deu errado

| O que apareceu | O que fazer |
|---|---|
| O navegador não abre `localhost:8899` | `make status`. Se a bolinha do `jupyter` não estiver verde, rode `make subir` |
| `ModuleNotFoundError: No module named 'liga'` | O notebook foi aberto fora da pasta `notebooks`. Feche e abra pelo painel da esquerda, dentro de `notebooks/` |
| `ErroNoBanco` ou `could not connect to server` | O banco caiu ou ainda está subindo. `make status`; se precisar, `make consertar` |
| `relation "fato_pedidos" does not exist` | O DW não foi carregado. Rode `make carregar` |
| O gráfico não aparece | Rode de novo a célula do `semanas` e depois a do `plot` |

Mais casos no [FAQ](../../docs/faq.md).

## ✅ Antes de seguir

* [ ] Abri o JupyterLab e o notebook 01
* [ ] Rodei todas as células sem erro
* [ ] Sei o grão das quatro fatos
* [ ] Entendi por que a `dim_pessoas` tem mais linhas que pessoas
* [ ] Entendi por que o rótulo dos últimos dias não é confiável
* [ ] `make conferir e=1` termina com **✅ Etapa 1 conferida**

---

# ➡️ Continue em [trilha/02_notebook_herdado/README.md](../02_notebook_herdado/README.md)
