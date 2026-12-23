# 🧪 Liga Sudoers — Modelagem de Dados para Cientistas de Dados

> 🗺️ **Na Jornada, este curso é «O número que mente».** Você prepara a tabela certa para que a análise responda com a verdade, e não com um número bonito e errado.
> Veja onde ele fica no [Mapa da Jornada](https://sudoers-ai.github.io/#/mapa/jornada_dados_modelagem_ds) e [como a Jornada funciona](https://sudoers-ai.github.io/#/como).

![Desafio Engenheiro de Dados](Desafio%20-%20Jornada%20Engenharia%20de%20Dados.png "Desafio Engenheiro de Dados")

> Parte da **Jornada de Dados**. Na disciplina de modelagem para engenheiros
> ([`jornada_dados_modelagem`](https://github.com/sudoers-ai/jornada_dados_modelagem)),
> o transacional vira um Data Warehouse. Aqui o Data Warehouse vira **tabelas que um
> modelo de machine learning consegue usar sem ser enganado**.
>
> Este repositório é **autocontido**: não depende de nenhum outro. Você só precisa de
> Docker e `make`.

Bem-vindo ao Mapa do Cientista de Dados, módulo **Modelagem de Dados**. Você entra na
Liga Sudoers como cientista de dados e herda duas coisas: um Data Warehouse bem feito e
um notebook de antifraude que dizia ter **AUC de 0,99** — e que, em produção, não pegava
nem metade das fraudes.

O algoritmo estava certo. A **tabela** estava errada. Esta disciplina é sobre isso.

---

## 🎯 O que você vai aprender

Não é "como treinar um modelo" (o modelo aqui é sempre o mesmo, simples e fixo). É **como
desenhar a tabela que o modelo recebe**, porque é nela que mora a maior parte dos erros
que fazem um modelo funcionar no notebook e falhar em produção.

| Conceito | A pergunta que ele responde |
|---|---|
| **Grão** | "O que é uma linha da minha tabela de treino?" |
| ***Point-in-time*** | "O que se sabia **naquele momento**?" |
| **Vazamento de dados** | "Esta coluna existe na hora em que o modelo vai ser usado?" |
| **Maturação do rótulo** | "Este rótulo já pode ser confiado?" |
| **Divisão temporal** | "Estou testando o futuro ou o passado?" |
| **Grade completa** | "E os dias, meses e clientes **sem** evento?" |
| **Censura** | "Quem ainda não teve tempo de acontecer pode ser julgado?" |

Ao final você terá construído **nove tabelas** da camada analítica, cada uma conferida
linha a linha contra o modelo de referência, e visto com os próprios olhos a diferença
entre um número de notebook e um número de produção.

---

## 🧭 Como a disciplina funciona

```
  VOCÊ CONSTRÓI              O REPOSITÓRIO CONFERE               VOCÊ VÊ O EFEITO
┌─────────────────┐       ┌───────────────────────────┐       ┌──────────────────────┐
│ notebook guiado │       │ make conferir t=<tabela>  │       │ make avaliar         │
│ no JupyterLab   │ ────► │                           │ ────► │                      │
│ (SQL + pandas)  │       │ ✅ igual à referência     │       │ notebook × produção  │
│                 │       │ ❌ diz a coluna e a linha │       │                      │
└─────────────────┘       └───────────────────────────┘       └──────────────────────┘
```

1. **Cada etapa é um notebook guiado.** Ele explica o motivo, mostra o erro comum
   acontecendo e depois constrói a tabela certa. Você roda célula por célula.
2. **O modelo já está desenhado.** O contrato das nove tabelas está em
   [`modelagem/dbml/analytics.dbml`](./modelagem/dbml/analytics.dbml): o grão, as
   colunas e a regra de cada uma.
3. **Toda etapa termina com uma prova.** A conferência compara a sua tabela com a
   referência — estrutura, grão e conteúdo, linha a linha. Se uma feature sua usar
   informação do futuro, ela aponta a coluna, mostra um exemplo e dá uma dica.
4. **Dois comandos dizem onde você está.** `make status` mostra o que já foi feito em
   cada etapa e qual é a próxima; `make conferir e=N` confere a etapa `N`, item por item.
   (No notebook, `progresso()` mostra o mesmo avanço em forma de placar.)
5. 🧭 **Travou?** A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir e=N` para ver o que falta e peça ajuda na **Recepção** da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta.

---

## ✅ Pré-requisitos

* [ ] **Docker** e **Docker Compose v2**
* [ ] **`make`** — todos os comandos da trilha começam com ele
* [ ] ~3 GB de RAM livres e ~4 GB de disco
* [ ] Um navegador (o JupyterLab abre nele)

> **Você não precisa instalar Python, Jupyter, pandas nem PostgreSQL.** Tudo roda
> dentro de containers.

### 🪟 Estou no Windows (a maioria da turma)

Siga primeiro o guia **[Preparando o Windows](./docs/windows.md)**. Ele instala o WSL2,
o Docker Desktop e o `make`, e baixa o repositório no lugar certo. Leva uns 20
minutos, uma vez só.

> ⚠️ No Windows, **todos os comandos da trilha são digitados no terminal do Ubuntu
> (WSL)**, nunca no PowerShell. O JupyterLab, esse sim, você abre no navegador do
> próprio Windows.

Ao terminar o guia, continue do passo [3. Confira o terreno](#3-confira-o-terreno).

### 🐧 Estou no Linux ou no Mac

Além do Docker, falta só o `make`, que não vem com o Docker:

| Sistema | Como instalar |
|---|---|
| Ubuntu / Debian | `sudo apt update && sudo apt install make` |
| Fedora | `sudo dnf install make` |
| Mac | `xcode-select --install` |

---

## ▶️ Começando em 5 minutos

### 1. Baixe o repositório

Digite uma linha de cada vez:

```bash
mkdir -p ~/jornada
cd ~/jornada
git clone https://github.com/sudoers-ai/jornada_dados_modelagem_ds.git
cd jornada_dados_modelagem_ds
```

É a mesma pasta do botão **Instalar**, então a Jornada reconhece a cópia. Se ela já estiver aberta, recarregue a página.

Já baixou em outra pasta e ainda não clicou em **Instalar**? No terminal, crie a pasta com `mkdir -p ~/jornada`, mova o curso com `mv ~/jornada_dados_modelagem_ds ~/jornada/` (se você baixou em outro lugar, troque `~/jornada_dados_modelagem_ds` por ele) e recarregue a página. Se já clicou, peça ajuda na Recepção da Liga antes de mover.

(No Windows você já fez isso no [guia de preparação](./docs/windows.md).)

### 2. Confira se você tem o `make`

<!-- rodar: shell -->
```bash
make --version
```

```text
GNU Make 4.3
```

Se aparecer `make: command not found`: no Windows, você provavelmente está no
PowerShell — abra o terminal do **Ubuntu**. No Linux ou no Mac, instale com a tabela
acima.

### 3. Confira o terreno

<!-- rodar: shell -->
```bash
make verificar
```

```
Conferindo o ambiente

  ✅ Docker respondendo (29.9.0)
  ✅ Docker Compose v2 (5.6.0)
  ✅ porta 5450 livre (PostgreSQL (o Data Warehouse))
  ✅ porta 8899 livre (JupyterLab)
  ✅ memória disponível para o Docker: 31 GB

Tudo certo. Próximo passo: make subir
```

### 4. Instale as ferramentas e suba o ambiente

Você vai precisar do Docker aberto. Só isso.

<!-- rodar: shell -->
```bash
make instalar
```

`make instalar` baixa as ferramentas prontas da Jornada (as imagens da família e
a foto dos dados da Liga). Só na primeira vez; depois fica guardado no seu
computador.

<!-- rodar: shell -->
```bash
make subir
```

`make subir` liga tudo e **carrega o Data Warehouse** com os dados da Liga (menos
de um minuto). Na primeira vez, se faltar alguma imagem, ele ainda a baixa. No fim:

```
...
 itens_vendidos | pedidos | clientes |     de     |    ate
----------------+---------+----------+------------+------------
          14976 |    5000 |      500 | 2026-03-05 | 2026-09-01
(1 row)

✅ Data Warehouse carregado.

  Tudo no ar. Abra o JupyterLab: http://localhost:8899
  Primeira vez? Continue em trilha/01_conhecer_o_dw/README.md
  Voltando?     make status mostra onde voce parou
```

Nas próximas vezes, `make subir` é rápido e **não apaga o seu trabalho**: ele avisa que
o DW já está carregado.

> **Dica:** se um dia aparecer "há versão nova", é porque a Jornada melhorou as
> ferramentas. Enquanto você estiver no meio de um desafio, nada muda. Quando
> quiser atualizar, feche os desafios abertos e rode `make atualizar` (ele troca
> as imagens e recarrega os dados da Liga).

### 5. Abra o JupyterLab

No navegador (no Windows, o navegador do próprio Windows): **http://localhost:8899**

Abre direto na pasta `notebooks`, com os sete notebooks da trilha. Não pede senha.

### 6. Veja onde você está

<!-- rodar: shell -->
```bash
make status
```

```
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
  11 conferência IA   ⬜ analytics.ds_receita_uf

  ➡️  Continue na etapa 1 - Conhecer o DW
     roteiro:  trilha/01_conhecer_o_dw/README.md
     notebook: 01_conhecer_o_dw.ipynb   (no JupyterLab: http://localhost:8899)
  O detalhe de uma etapa, item por item: make conferir e=1   (de 0 a 11)
```

Leia assim:

* **serviços** — tem que dizer `2 de 2 prontos`, com as duas bolinhas verdes. Bolinha
  amarela é serviço ainda iniciando: espere alguns segundos e rode de novo. Vermelha é
  serviço parado: `make subir`.
* **as linhas numeradas** são as etapas da trilha. ✅ é o que já está feito e ⬜ o que
  ainda falta. Agora está quase tudo em ⬜: você ainda não começou.
* **a linha com ➡️** diz qual é a próxima etapa, qual roteiro ler e qual notebook abrir.

Guarde este comando: é com ele que você começa toda aula.

### 7. Confira a etapa

Toda etapa da trilha termina do mesmo jeito: com `make conferir e=N`, em que `N` é o
número da etapa. Ele confere, item por item, se a etapa está completa. A preparação do
ambiente é a etapa 0:

<!-- rodar: shell -->
```bash
make conferir e=0
```

```
Conferindo a etapa 0 - Ambiente (README.md)

  ✅ os 2 serviços estão prontos (healthy): postgres, jupyter
  ✅ Data Warehouse carregado: as 11 tabelas do modelo (7 dimensões e 4 fatos), 5.000 pedidos, de 2026-03-05 a 2026-09-01
  ✅ os schemas do seu trabalho existem: analytics (as suas tabelas) e legado (o notebook herdado)
  ✅ JupyterLab responde: http://localhost:8899
  ✅ os 11 notebooks da trilha estão na pasta notebooks/

✅ Etapa 0 conferida. Roteiro seguinte: trilha/01_conhecer_o_dw/README.md
```

Cinco ✅ e a frase **Etapa 0 conferida**: o ambiente está pronto. Se aparecer um ❌, o
texto dele diz o que fazer.

---

## 🗺️ A trilha

Cada etapa tem um **roteiro** (README da pasta `trilha/`) e um **notebook** (pasta
`notebooks/`). Leia o roteiro, depois abra o notebook. Siga na ordem.

| # | Etapa | Na disciplina | Notebook | Você constrói | A prova |
|---|---|---|---|---|---|
| 1 | [Conhecer o DW](./trilha/01_conhecer_o_dw/README.md) | base | `01_conhecer_o_dw` | — | entender o grão de cada fato |
| 2 | [O notebook herdado](./trilha/02_notebook_herdado/README.md) | base | `02_notebook_herdado` | — | `make avaliar t=legado` |
| 3 | [Feature table do cliente](./trilha/03_feature_table/README.md) | **conta** | `03_feature_table` | `fs_cliente` | `make conferir t=fs_cliente` |
| 4 | [Tabela de treino](./trilha/04_tabela_de_treino/README.md) | **conta** | `04_tabela_de_treino` | `ds_pedido_fraude` | `make conferir` e `make avaliar t=fraude` |
| 5 | [Painel cliente × mês](./trilha/05_painel/README.md) | extra | `05_painel` | `ds_cliente_mes` | `make conferir t=ds_cliente_mes` |
| 6 | [Série temporal](./trilha/06_serie_temporal/README.md) | extra | `06_serie_temporal` | `ds_peso_dia` | `make conferir t=ds_peso_dia` |
| 7 | [Rótulo por regra](./trilha/07_rotulo_por_regra/README.md) | extra | `07_rotulo_por_regra` | `ds_entrega` | `make conferir t=ds_entrega` |
| 8 | [JSON e arrays](./trilha/08_json_e_arrays/README.md) | **conta** | `08_json_e_arrays` | `fs_pedido_cesta` | `make conferir t=fs_pedido_cesta` |
| 9 | [Coorte e funil](./trilha/09_coorte_e_funil/README.md) | **conta** | `09_coorte_e_funil` | `ds_coorte` | `make conferir t=ds_coorte` |
| 10 | [Camada de métricas](./trilha/10_camada_de_metricas/README.md) | **conta** | `10_camada_de_metricas` | `ds_metricas_mes` | `make conferir t=ds_metricas_mes` |
| 11 | [Conferência de consulta por IA](./trilha/11_conferencia_ia/README.md) | **conta** | `11_conferencia_ia` | `ds_receita_uf` | `make conferir t=ds_receita_uf` |
| 12 | [Desafios](./desafios/desafios.md) | — | — | o que você quiser | os seus entregáveis |

Tempo estimado: de 6 a 9 horas. O ambiente guarda o seu progresso entre uma aula e
outra.

> **Na disciplina:** as etapas marcadas **conta** (a 3, a 4 e da 8 à 11) são as que
> valem para a disciplina. As marcadas **extra** (5, 6 e 7) continuam na trilha, mas são
> **opcionais**: aprofundam o assunto e você pode fazê-las depois. As de **base** (1 e 2)
> são leitura e investigação, feitas por todos antes de construir.

Toda etapa termina com o mesmo comando, `make conferir e=N` (o `N` é o número da etapa
na tabela acima), e `make status` mostra a qualquer momento onde você está. Os dois
estão explicados logo abaixo.

---

## 🧭 Onde eu parei? Fiz certo?

Dois comandos acompanham você pela trilha inteira. Eles olham o **estado** do ambiente
(as tabelas no banco e os notebooks salvos na pasta), e não o que você digitou. E não
mexem no seu trabalho: pode rodar quantas vezes quiser.

```bash
make status          # onde eu parei?  os serviços e o resumo de cada etapa
make conferir e=4    # fiz certo?      uma etapa (aqui, a 4), item por item
```

### `make status` — onde eu parei?

É o comando do começo de cada aula. Este é o de quem terminou a etapa 3:

```
  serviços  2 de 2 prontos
   ● postgres   ● jupyter

  0 ambiente          ✅ DW carregado (5.000 pedidos)   ✅ JupyterLab responde
  1 conhecer o DW     ✅ notebook 01 rodado
  2 notebook herdado  ✅ dataset do notebook herdado salvo
  3 feature table     ✅ analytics.fs_cliente conferida
  4 tabela de treino  ⬜ analytics.ds_pedido_fraude
  5 painel            ⬜ analytics.ds_cliente_mes
  6 série temporal    ⬜ analytics.ds_peso_dia
  7 rótulo por regra  ⬜ analytics.ds_entrega
  8 JSON e arrays     ⬜ analytics.fs_pedido_cesta
  9 coorte e funil    ⬜ analytics.ds_coorte
  10 camada de métricas  ⬜ analytics.ds_metricas_mes
  11 conferência IA   ⬜ analytics.ds_receita_uf

  ➡️  Continue na etapa 4 - Tabela de treino do antifraude
     roteiro:  trilha/04_tabela_de_treino/README.md
     notebook: 04_tabela_de_treino.ipynb   (no JupyterLab: http://localhost:8899)
  O detalhe de uma etapa, item por item: make conferir e=4   (de 0 a 11)
```

✅ é o que já está feito, ⬜ o que falta, e as linhas depois do ➡️ dizem qual roteiro ler
e qual notebook abrir. Uma tabela que existe mas ainda não bate com a referência aparece
com ⚠️ e o número de pendências.

> A etapa 1 é de leitura: o único rastro dela é o notebook 01 **salvo** com as células
> rodadas. Se você rodou e ela continua em ⬜, salve o notebook (`Ctrl + S`) e rode o
> `make status` de novo.

### `make conferir e=N` — fiz certo?

É o comando do **fim** de cada etapa (o roteiro lembra você). Ele mostra um item por
linha:

| Símbolo | Quer dizer | O que fazer |
|---|---|---|
| ✅ | Está feito e está certo | Nada |
| ❌ | Falta fazer, ou ficou diferente do esperado | O texto do ❌ diz o que resolve (o trecho do roteiro, ou um exemplo e uma dica). Corrija e confira de novo |
| ⚠️ | Um lembrete (o notebook ainda não foi salvo, por exemplo) | Leia; não impede de seguir |

Por exemplo, quem chega à etapa 2 e ainda não rodou o notebook herdado vê:

```
Conferindo a etapa 2 - O notebook herdado (trilha/02_notebook_herdado/README.md)

  ❌ legado.dataset_fraude ainda não existe (passo 2, Parte A: rode as células do notebook 02 até a que imprime "legado.dataset_fraude salvo")

1 item a corrigir. O texto de cada ❌ diz como resolver. Roteiro desta etapa: trilha/02_notebook_herdado/README.md

make: *** [Makefile:92: conferir] Error 1
```

O ❌ diz o que falta (o dataset do notebook herdado) e onde está a solução (o passo 2
do roteiro, Parte A).

> A última linha, `make: *** [...] Error 1`, aparece sempre que há um ❌. Não é um erro
> novo: é só o `make` avisando que a conferência não passou.

O que cada conferência olha:

| Comando | Roteiro | O que é conferido |
|---|---|---|
| `make conferir e=0` | este README | os 2 serviços prontos, o DW carregado, o JupyterLab respondendo, os 11 notebooks na pasta |
| `make conferir e=1` | [Conhecer o DW](./trilha/01_conhecer_o_dw/README.md) | o DW inteiro e o notebook 01 rodado e salvo (a etapa é de leitura) |
| `make conferir e=2` | [O notebook herdado](./trilha/02_notebook_herdado/README.md) | o dataset do notebook herdado salvo em `legado.dataset_fraude` |
| `make conferir e=3` | [Feature table do cliente](./trilha/03_feature_table/README.md) | `analytics.fs_cliente` igual à referência |
| `make conferir e=4` | [Tabela de treino](./trilha/04_tabela_de_treino/README.md) | `analytics.ds_pedido_fraude` igual à referência |
| `make conferir e=5` | [Painel cliente × mês](./trilha/05_painel/README.md) | `analytics.ds_cliente_mes` igual à referência |
| `make conferir e=6` | [Série temporal](./trilha/06_serie_temporal/README.md) | `analytics.ds_peso_dia` igual à referência |
| `make conferir e=7` | [Rótulo por regra](./trilha/07_rotulo_por_regra/README.md) | `analytics.ds_entrega` igual à referência |
| `make conferir e=8` | [JSON e arrays](./trilha/08_json_e_arrays/README.md) | `analytics.fs_pedido_cesta` igual à referência |
| `make conferir e=9` | [Coorte e funil](./trilha/09_coorte_e_funil/README.md) | `analytics.ds_coorte` igual à referência |
| `make conferir e=10` | [Camada de métricas](./trilha/10_camada_de_metricas/README.md) | `analytics.ds_metricas_mes` igual à referência |
| `make conferir e=11` | [Conferência por IA](./trilha/11_conferencia_ia/README.md) | `analytics.ds_receita_uf` igual à referência |

Nas etapas 3 a 11, "igual à referência" são as cinco linhas que você já conhece do
`make conferir t=<tabela>` (ou do `conferir("<tabela>")` no notebook): a tabela existe,
as colunas e os tipos, o grão, o número de linhas e o conteúdo, linha a linha. Os dois
jeitos de conferir continuam valendo: `t=` olha **uma tabela**, `e=` olha **uma etapa**.

### Voltando para a aula seguinte

1. No terminal (no Windows, o do **Ubuntu**), entre na pasta do repositório e suba o
   ambiente: `make subir`. Ele avisa que o DW já está carregado e não apaga nada.
2. Rode `make status` e leia as linhas depois do ➡️.
3. Abra o JupyterLab (http://localhost:8899), o roteiro e o notebook que elas indicam,
   e continue de onde parou. Na dúvida sobre o que já fez dentro da etapa,
   `make conferir e=N` mostra item por item.
4. Ao terminar a etapa, rode o `make conferir e=N` dela.
5. Ao fim da aula, salve os notebooks (`Ctrl + S`) e rode `make derruba`: ele para os
   containers e **mantém** o seu trabalho.

---

## 🚨 Chamados do dia a dia

Depois da trilha, vem o trabalho de verdade: alguém da empresa abre um chamado, e o
problema aparece **no seu ambiente**. São 9 chamados em três níveis: 🟢 Júnior
(`j1` a `j3`), 🟡 Pleno (`p1` a `p3`) e 🔴 Sênior (`s1` a `s3`).

| Comando | O que faz |
|---|---|
| `make cenarios` | lista os chamados: abertos, resolvidos e as dicas vistas |
| `make cenario c=j1` | abre o chamado `j1`: cria o problema e mostra o pedido |
| `make dica c=j1` | a próxima dica (são 3: onde olhar, o que está errado, como resolver) |
| `make conferir c=j1` | resolveu? sem estragar o resto? |
| `make cenario c=0` | desfaz os chamados abertos (os seus arquivos ficam) |

Cada chamado do Júnior e do Pleno entrega uma view no schema `chamados` e o arquivo que
a cria, `chamados/j1.sql` (no JupyterLab, a pasta `chamados` fica na raiz). Você corrige o
arquivo, recria a view com `make sql f=chamados/j1.sql` e confere. O problema está
sempre na consulta: mexer nas tabelas do DW não resolve, e o `make conferir` percebe.
No 🟢 Júnior, o pedido diz onde olhar (cerca de 1 hora por chamado). No 🟡 Pleno, o pedido
traz só o sintoma: a causa fica escondida, e o trabalho começa pela investigação (cerca de
2 horas por chamado). No 🔴 Sênior (cerca de 3 horas por chamado), o pedido diz o que
precisa acontecer, e o como é decisão sua: além das views, você reescreve uma carga (`s2`)
e escreve testes de dados (`s3`). A conferência roda o seu trabalho em vários casos, numa
transação que ela desfaz no fim: as suas tabelas não mudam. Comece pelo Júnior.

> Quem é da Liga Sudoers (Os escolhidos) abre os chamados pela **Jornada**, na tela
> **Meu trabalho**. Lá o chamado tem relógio, cada dica mostra o preço antes de abrir e
> cada chamado resolvido vale tokens de conhecimento da Liga.

Para quem mantém o repositório: [como os chamados são feitos](./cenarios/README.md).

---

## 🚪 O que subiu

| Serviço | Endereço | Para quê |
|---|---|---|
| **JupyterLab** | http://localhost:8899 | onde você trabalha |
| **PostgreSQL** | `localhost:5450`, banco `liga_sudoers_dw`, usuário `sudoers`, senha `password` | o Data Warehouse (se quiser usar DBeaver ou outro cliente) |

O banco tem três *schemas* que importam:

| Schema | O que tem | Quem escreve |
|---|---|---|
| `public` | o Data Warehouse que você recebeu: 7 dimensões e 4 fatos | ninguém (é a fonte) |
| `analytics` | as **suas** tabelas | você |
| `legado` | o dataset do notebook herdado | o notebook da etapa 2 |

---

<!-- videos:inicio apoio -->
## 🎬 Cortes de apoio

Cortes rápidos sobre modelagem, métricas de classificação e o papel da ciência de dados.

**Modelagem dimensional e dados**

- [Modelagem Dimensional  Contexto e Evolução dos Dados](https://www.youtube.com/shorts/Pa35qsl8qfw)
- [Dado não estruturado também tem valor](https://www.youtube.com/shorts/xqwtyWzLCPk)
- [Feature Store está mudando o jogo no Machine Learning](https://www.youtube.com/shorts/jC7NVm31doc)

**O que é Data Science e o papel na equipe**

- [O que é Data Science, afinal?](https://www.youtube.com/shorts/bCnhEoy9ZgM)
- [Ciência de dados é apenas para estatísticos?](https://www.youtube.com/shorts/H_NRCXpXFMM)
- [Não confunda Data Science com Data Engineering](https://www.youtube.com/shorts/Vi6kzSpgGiU)
- [Machine Learning vs Inteligência Artificial: Qual é a diferença?](https://www.youtube.com/shorts/Vo7yEkeOvC8)
- [Introdução ao Data Science, um pouco da jornada. #datascience #bigdata](https://www.youtube.com/shorts/dlQA-kJUR5c)
- [O que REALMENTE fazem os Engenheiros de Dados](https://www.youtube.com/shorts/YoMq30qhiK8)

**Métricas de classificação**

- [A fórmula do Recall: VP ÷ (VP + FN)](https://www.youtube.com/shorts/R8uMKFJXIh8)
- [Recall: a métrica que não deixa caso escapar](https://www.youtube.com/shorts/VbYEnyKhR5g)
- [A fórmula da Precisão: VP ÷ (VP + FP)](https://www.youtube.com/shorts/lNCa-eJJVy0)
- [Precisão: das previsões positivas, quantas acertam?](https://www.youtube.com/shorts/0dFPqOGJH5M)
- [Falso Positivo: quando o modelo acusa um inocente](https://www.youtube.com/shorts/tTtq4vYoOTU)
- [Falso Positivo x Falso Negativo: entenda a diferença](https://www.youtube.com/shorts/R64VmSkL-jg)
- [Matriz de Confusão: o que a Precisão e o Recall NÃO te contam](https://www.youtube.com/shorts/BJUpDDMw948)
- [Sensibilidade: quantos doentes seu modelo encontra?](https://www.youtube.com/shorts/qAgx8YLSyNQ)
- [Especificidade: os negativos que o modelo acerta](https://www.youtube.com/shorts/phW8kudmbnI)
- [Acurácia: a métrica mais usada (e a mais perigosa)](https://www.youtube.com/shorts/NpTYKzUGZ4c)
- [Quando NÃO usar a Acurácia](https://www.youtube.com/shorts/kRQX43zV_2Y)
- [Matriz de Confusão: onde mora o Recall](https://www.youtube.com/shorts/XFm_OKrgxCA)
- [Como avaliar seu modelo pela Matriz de Confusão](https://www.youtube.com/shorts/hq9AOHdr2qk)
- [Os erros do modelo ficam fora da diagonal](https://www.youtube.com/shorts/5DfdQbnW1H4)
- [Sensibilidade x Especificidade: qual importa mais?](https://www.youtube.com/shorts/uSo_NZBlDD8)
- [LIME: modelos interpretáveis localmente](https://www.youtube.com/shorts/X1v16FyS6ZM)

**Correlação**

- [Correlação: quanto mais próximo de 1, mais forte](https://www.youtube.com/shorts/--VqBkeOmCg)
<!-- videos:fim apoio -->

<!-- videos:inicio aprofundar -->
## Para aprofundar

Aulas do [Curso do Data Science até o Machine Learning](https://www.youtube.com/playlist?list=PLG3GQy8QFLFg), do Curso Data Modeling e da playlist [A História do Bit](https://www.youtube.com/playlist?list=PLN6BLxkzCZuM) que não ficaram em nenhuma etapa da trilha.

**Modelagem de dados (Curso Data Modeling)**

- [Data Modeling 01 - Introdução ao ambiente](https://www.youtube.com/watch?v=Kc-mmy8eMcA)
- [Data Modeling 02 - DER e ambiente transacional](https://www.youtube.com/watch?v=_fgJFmmQVaU)
- [Data Modeling 07 - O Poder do ETL e do SQL para manipular os dados.](https://www.youtube.com/watch?v=DHinno_tFmc)
- [Data Modeling 08 - Movendo Dados com ETL](https://www.youtube.com/watch?v=QoO1Q0JsrBs)
- [Data Modeling 04 - Dashboards Operacionais](https://www.youtube.com/watch?v=ZLtfLNKB3l4)
- [Data Modeling 09 - Brincando com as ferramentas de BI](https://www.youtube.com/watch?v=BgMohyMNDxo)
- [Transformando dados em informação](https://medium.com/@aquino.vale/transformando-dados-em-informa%C3%A7%C3%A3o-393c8cb8298d) — artigo
- [NoSQL na Era da Informação](https://medium.com/@aquino.vale/nosql-na-era-da-informa%C3%A7%C3%A3o-302c6ac9903f) — artigo

**A História do Bit**

- [Capítulo 06 — A Era da Análise: Quando os Dados se Tornaram Território](https://www.youtube.com/watch?v=IIWcsmJIFgw)
- [Capítulo 06 — A Era da Análise: Quando os Dados se Tornaram Território](https://medium.com/@aquino.vale/cap%C3%ADtulo-06-a-era-da-an%C3%A1lise-quando-os-dados-se-tornaram-territ%C3%B3rio-30b7c5f8585e) — artigo
- [Capítulo 4 — A Forma do Conhecimento: Da Tábua de Argila ao Data Vault](https://medium.com/@aquino.vale/cap%C3%ADtulo-4-a-forma-do-conhecimento-da-t%C3%A1bua-de-argila-ao-data-vault-7ab29ea18c50) — artigo

**Nomes parecidos, com Python**

- [Similaridade entre String](https://medium.com/@aquino.vale/similaridade-entre-string-70f8dc2975c6) — artigo
<!-- videos:fim aprofundar -->

Deixe seu like e comentário nos vídeos do YouTube, isso ajuda e incentiva nosso trabalho.

---

## 📚 Material de apoio

* [📐 Do star schema à tabela de treino](./docs/modelagem.md) — o texto que explica o **porquê** de tudo
* [📖 Glossário](./docs/glossario.md) — grão, point-in-time, vazamento, censura... em português claro
* [🪟 Preparando o Windows](./docs/windows.md) — WSL2, Docker Desktop e `make`
* [✅ Checklist do aluno](./docs/checklist.md) — para marcar o que já fez
* [🔎 Validação por evidências](./docs/validacao_evidencia.md) — o comando de prova de cada etapa
* [❓ FAQ](./docs/faq.md) — erros comuns e como resolver
* [⌨️ Comandos](./docs/comandos.md) — todo `make` e o que ele faz
* [👩‍💻 Perfis](./docs/perfis.md) — cientista de dados, engenheiro de ML, analytics engineer
* [📐 Os modelos e o contrato](./modelagem/README.md) — os `.dbml` e os diagramas
* [🏗️ De onde vem o DW](./carga/README.md) — o gerador, o transacional e o ETL
* [🔗 Integração com os outros repositórios](./integracao/README.md) — **opcional**

---

## 🧰 Comandos do dia a dia

```bash
make ajuda          # lista todos os comandos
make status         # onde eu parei? os serviços e o resumo de cada etapa
make conferir e=3   # fiz certo? confere uma etapa (aqui, a 3), item por item
make conferir       # confere todas as suas tabelas de uma vez
make progresso      # o seu placar (o mesmo do progresso() no notebook)
make cenarios       # os chamados do dia a dia (depois da trilha)
make derruba        # para tudo, MANTENDO o seu trabalho (use ao fim da aula)
make subir          # volta de onde parou
make diagnostico    # relatório completo para mandar ao instrutor
```

---

## 🤝 Contribuição

Contribuições são bem-vindas! Abra uma *issue* ou envie um *pull request*.

## 📜 Licença

Este projeto está licenciado sob a **Licença SUDOERS**.

---

# ➡️ Comece em [trilha/01_conhecer_o_dw/README.md](./trilha/01_conhecer_o_dw/README.md)
