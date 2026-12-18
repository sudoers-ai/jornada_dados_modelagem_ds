# ✅ Checklist do aluno

> ⬅️ [README principal](../README.md)

Use este checklist para não se perder entre as etapas. Marque cada item
**somente depois de ver a evidência** correspondente. O detalhe de cada
evidência está em [validacao_evidencia.md](./validacao_evidencia.md).

Dois comandos ajudam a preencher esta lista: `make status` mostra onde você
parou, e `make conferir e=N` confere a etapa `N`, item por item.

> **Na disciplina:** contam as etapas 3, 4 e da 8 à 11; as etapas 5, 6 e 7 são
> **extra** — continuam na trilha, mas são opcionais e servem para aprofundar o
> assunto. A tabela da trilha no [README](../README.md) marca cada etapa.

### 0) Preparação do ambiente

* [ ] **Windows:** segui o guia [Preparando o Windows](./windows.md) e estou no terminal do Ubuntu (WSL)
* [ ] Docker e Docker Compose v2 instalados
* [ ] `make --version` mostra a versão do `make`
* [ ] `make verificar` terminou com **Tudo certo**
* [ ] `make subir` terminou com **Tudo no ar**
* [ ] `make status` mostra **2 de 2 prontos**
* [ ] `make conferir e=0`: **Etapa 0 conferida**
* [ ] http://localhost:8899 abre o JupyterLab na pasta `notebooks`

### 1) Conhecer o DW

* [ ] Rodei o notebook `01_conhecer_o_dw` inteiro, sem erro
* [ ] Sei o grão das quatro fatos
* [ ] Sei por que juntar com a `dim_pessoas` pelo `id` multiplica linhas
* [ ] Sei por que a fraude da última semana parece menor
* [ ] Salvei o notebook (`Ctrl + S`) e `make conferir e=1` deu **Etapa 1 conferida**, sem ⚠️

### 2) O notebook herdado

* [ ] Vi o AUC de 0,986 no notebook
* [ ] `make avaliar t=legado` mostrou a queda para 0,627 em produção
* [ ] Sei explicar os sete erros
* [ ] `make progresso` mostra a etapa 2 como **investigado**
* [ ] `make conferir e=2`: **Etapa 2 conferida**

### 3) Feature table do cliente — conta para a disciplina

* [ ] `make conferir t=fs_cliente` deu ✅ (90.500 linhas)
* [ ] Fiz o "experimente errar" e vi a conferência apontar a coluna
* [ ] `make conferir e=3`: **Etapa 3 conferida**

### 4) Tabela de treino — conta para a disciplina

* [ ] `make conferir t=ds_pedido_fraude` deu ✅ (5.000 linhas)
* [ ] `make avaliar t=fraude` mostrou notebook e produção iguais (0,942)
* [ ] `make conferir e=4`: **Etapa 4 conferida**

### 5) Painel cliente × mês — extra (opcional)

* [ ] `make conferir t=ds_cliente_mes` deu ✅ (2.500 linhas)
* [ ] `make conferir e=5`: **Etapa 5 conferida**

### 6) Série temporal — extra (opcional)

* [ ] `make conferir t=ds_peso_dia` deu ✅ (895 linhas)
* [ ] `make conferir e=6`: **Etapa 6 conferida**

### 7) Rótulo por regra — extra (opcional)

* [ ] `make conferir t=ds_entrega` deu ✅ (4.599 linhas)
* [ ] `make conferir e=7`: **Etapa 7 conferida**

### 8) JSON e arrays: a cesta — conta para a disciplina

* [ ] `make conferir t=fs_pedido_cesta` deu ✅ (5.000 linhas)
* [ ] `make conferir e=8`: **Etapa 8 conferida**

### 9) Coorte e funil — conta para a disciplina

* [ ] `make conferir t=ds_coorte` deu ✅ (15 linhas)
* [ ] `make conferir e=9`: **Etapa 9 conferida**

### 10) Camada de métricas — conta para a disciplina

* [ ] `make conferir t=ds_metricas_mes` deu ✅ (5 linhas)
* [ ] `make conferir e=10`: **Etapa 10 conferida**

### 11) Conferência de consulta por IA — conta para a disciplina

* [ ] `make conferir t=ds_receita_uf` deu ✅ (10 linhas)
* [ ] `make conferir e=11`: **Etapa 11 conferida**
* [ ] `make progresso` termina com **6 de 6 etapas com prova concluídas** e **🏁 Trilha completa**

### 12) Desafios

* [ ] Escolhi o meu nível em [desafios/desafios.md](../desafios/desafios.md)
* [ ] Entregáveis prontos

### 13) Chamados do dia a dia

* [ ] `make cenarios` lista os chamados do Júnior, do Pleno e do Sênior
* [ ] Abri o primeiro: `make cenario c=j1`
* [ ] `make conferir c=j1`: **Chamado j1 resolvido**
* [ ] `make conferir c=j2` e `make conferir c=j3`: resolvidos
* [ ] Pleno: abri o primeiro, `make cenario c=p1`
* [ ] `make conferir c=p1`: **Chamado p1 resolvido**
* [ ] `make conferir c=p2` e `make conferir c=p3`: resolvidos
* [ ] Sênior: abri o primeiro, `make cenario c=s1`
* [ ] `make conferir c=s1`: **Chamado s1 resolvido**
* [ ] `make conferir c=s2` e `make conferir c=s3`: resolvidos

### Ao fim de cada aula

* [ ] Salvei os notebooks no JupyterLab (`Ctrl + S`)
* [ ] `make derruba` (para os containers e **mantém** o seu progresso)
