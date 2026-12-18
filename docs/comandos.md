# ⌨️ Comandos

> ⬅️ [README principal](../README.md)

Todo `make` deste repositório é um atalho para um ou mais comandos `docker`.
Esta página mostra o que está por trás de cada um: serve para entender o que
o atalho faz e para investigar quando algo dá errado. Rode sempre na **pasta
raiz** do repositório.

> O `make` é pré-requisito da trilha. Se você ainda não tem, veja os
> [pré-requisitos](../README.md#-pré-requisitos). No Windows, tudo desta
> página é digitado no terminal do Ubuntu (WSL): veja
> [Preparando o Windows](./windows.md).

## Ambiente

| `make` | Comando equivalente | Para quê |
|---|---|---|
| `make verificar` | `bash scripts/verificar.sh` | confere Docker, portas e memória antes de subir |
| `make subir` | `docker compose up -d --build` e `bash carga/carregar.sh` (no container) | sobe tudo e carrega o DW na primeira vez |
| `make status` | `bash scripts/status.sh` (para a lista crua dos containers: `docker compose ps -a`) | os serviços estão prontos? o que já fiz em cada etapa? qual é a próxima? |
| `make derruba` | `docker compose down` | para tudo, **mantendo** dados e trabalho |
| `make limpar` | `bash scripts/limpar.sh`: mostra o que vai apagar, pede `APAGAR` e roda `docker compose down -v` | para tudo e **apaga o banco** (os notebooks ficam) |
| `make logs s=jupyter` | `docker compose logs -f jupyter` | segue os logs de um serviço (`Ctrl + C` sai) |
| `make consertar` | `docker compose up -d --force-recreate` | recria os containers sem apagar dados |
| `make diagnostico` | `bash scripts/diagnostico.sh` | relatório para mandar ao instrutor |
| `make carregar` | `bash carga/carregar.sh` (no container) | carrega o DW se ainda não estiver carregado |
| `make carregar args=--limpar` | o mesmo, apagando tudo antes | volta o banco ao estado inicial, **apagando as suas tabelas** |

## Trabalho

| `make` | Comando equivalente | Para quê |
|---|---|---|
| `make jupyter` | — | mostra o endereço do JupyterLab |
| `make psql` | `docker exec -it modelagem_ds_postgres psql -U sudoers -d liga_sudoers_dw` | SQL direto no DW (saia com `\q`) |
| `make sql f=arquivo.sql` | `docker compose exec -T jupyter psql -v ON_ERROR_STOP=1 -f arquivo.sql` | roda um arquivo `.sql` no DW |

## Chamados do dia a dia

| `make` | Comando equivalente | Para quê |
|---|---|---|
| `make cenarios` | `bash scripts/cenario.sh listar` | os chamados: abertos, resolvidos e as dicas vistas |
| `make cenario c=j1` | `bash scripts/cenario.sh abrir j1` | cria o problema do chamado e mostra o pedido |
| `make dica c=j1` | `bash scripts/cenario.sh dica j1` | a próxima dica (são 3) |
| `make conferir c=j1` | `bash scripts/cenario.sh conferir j1` | resolveu? sem estragar o resto? |
| `make cenario c=0` | `bash scripts/cenario.sh abrir 0` | desfaz os chamados abertos (os seus arquivos ficam) |

Os quatro rodam `python -m liga.cenarios` dentro do container do Jupyter.

## Provas

| `make` | Equivalente no notebook | Para quê |
|---|---|---|
| `make conferir e=3` | — | fiz certo: confere a **etapa** 3 (de 0 a 11), item por item |
| `make progresso` | `progresso()` | o seu placar |
| `make conferir` | — | confere todas as suas tabelas |
| `make conferir t=fs_cliente` | `conferir("fs_cliente")` | confere uma tabela contra o contrato |
| `make avaliar t=legado` | `avaliar("legado")` | o notebook herdado: notebook × produção |
| `make avaliar t=fraude` | `avaliar("fraude")` | a sua tabela de treino: notebook × produção |
| `make gabarito t=fs_cliente` | — | aplica a resposta pronta de uma tabela |
| `make refazer t=fs_cliente` | — | apaga uma tabela sua para refazer do zero |

As tabelas, na ordem da trilha: `fs_cliente`, `ds_pedido_fraude`,
`ds_cliente_mes`, `ds_peso_dia`, `ds_entrega`.

> `make status` e `make conferir e=N` rodam `python -m liga.trilha` dentro do
> container do Jupyter (`docker compose exec jupyter python -m liga.trilha status`
> e `... conferir 3`). Nas etapas 3 a 7 eles usam a mesma conferência do
> `make conferir t=<tabela>`: `t=` olha uma tabela, `e=` olha uma etapa. O passo
> a passo está no [README](../README.md#-onde-eu-parei-fiz-certo).

## Dentro do notebook

A primeira célula de todo notebook importa as ferramentas:

```python
from liga import sql, executar, conferir, avaliar, progresso
```

| Função | O que faz |
|---|---|
| `sql("SELECT ...")` | roda uma consulta e devolve um *DataFrame* do pandas |
| `executar("CREATE TABLE ...")` | roda comandos que não devolvem linhas (cria tabelas, por exemplo) e diz ✅ ou ❌ |
| `conferir("tabela")` | a mesma conferência do `make conferir` |
| `avaliar("legado")` / `avaliar("fraude")` | a mesma avaliação do `make avaliar` |
| `progresso()` | o placar |

## Manutenção (para quem mantém o repositório)

| `make` | Para quê |
|---|---|
| `make testar-trilha` | executa os sete notebooks em ordem, num banco limpo, e confere tudo |
| `make testar-trilha args="--notebook 03"` | executa só o notebook 03, sem apagar nada |
| `make testar-cenarios` | abre, reprova, pede as dicas e desfaz cada chamado (`s=PASTA` testa também as soluções) |

Fora do `make`, na sua máquina (os dois precisam do `python3`):

| Comando | Para quê |
|---|---|
| `python3 tests/conferir_docs.py` | links, comandos `make` citados, gabaritos e notebooks dizem a mesma coisa (não precisa do Docker) |
| `make limpar SIM=1 && python3 tests/seguir_trilha.py --comparar` | segue a trilha do zero, como está escrita: roda cada comando marcado no README e nos roteiros (incluídos os `make conferir e=N`) e compara com a saída mostrada |
