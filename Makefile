# ==========================================================================
# Liga Sudoers - Modelagem de Dados para Cientistas de Dados - atalhos
#
#   make ajuda      lista tudo
#
# Todo `make` corresponde a comandos `docker` (veja docs/comandos.md).
#
# Dois atalhos acompanham a trilha inteira:
#   make status          onde eu parei?  (os servicos e o resumo de cada etapa)
#   make conferir e=N    fiz certo?      (uma etapa, item por item)
# ==========================================================================
.DEFAULT_GOAL := ajuda
SHELL := /bin/bash
DC    := docker compose
NO_JUPYTER := $(DC) exec -T jupyter
PSQL  := psql -v ON_ERROR_STOP=1 -U sudoers -d liga_sudoers_dw

# o container do Jupyter roda com o seu usuario (os notebooks salvos ficam seus)
export UID := $(shell id -u)
export GID := $(shell id -g)

$(shell [ -f .env ] || cp .env.example .env 2>/dev/null)
# as portas escolhidas no .env valem tambem para o verificar e para as mensagens
-include .env
export PORTA_POSTGRES PORTA_JUPYTER

# --- familia de imagens e momento de dados da Liga (peca comum: nao editar liga.mk) ---
# Este curso tem banco: o momento (o cadastro base da Liga) vem na imagem
# liga-dados, o Data Warehouse e construido a partir dele pela carga.
LIGA_SERVICO_BANCO := postgres
LIGA_VOLUME_BANCO  := pgdata
LIGA_DB_USER       := sudoers
LIGA_DB_NAME       := liga_sudoers_dw
LIGA_CMD_MOMENTO   := $(DC) exec -T postgres psql -tAqX -U sudoers -d liga_sudoers_dw -c "SELECT nome FROM liga.momento LIMIT 1"
LIGA_CMD_CONFERIR  := $(NO_JUPYTER) bash carga/conferir_momento.sh
include liga.mk

.PHONY: guarda-apagar ajuda verificar subir carregar status derruba limpar logs consertar diagnostico \
        jupyter psql sql conferir progresso avaliar gabarito refazer testar-trilha \
        cenario dica cenarios testar-cenarios \
        testar-docs testar-sem-solucao testar-com-solucao

ajuda:  ## mostra esta ajuda
	@echo ""
	@echo "  Liga Sudoers - Modelagem de Dados para Cientistas de Dados"
	@echo "  ---------------------------------------------------------------"
	@grep -hE '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
	  | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[1m%-16s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "  Etapas do make conferir e=N: 0 ambiente, 1 conhecer o DW, 2 notebook herdado,"
	@echo "  3 feature table, 4 tabela de treino, 5 painel, 6 serie temporal, 7 rotulo por regra,"
	@echo "  8 JSON e arrays, 9 coorte e funil, 10 camada de metricas, 11 conferencia por IA"
	@echo "  Chamados do dia a dia (depois da trilha): make cenarios"
	@echo ""

# ---------------------------------------------------------------- ambiente
verificar:   ## confere Docker, portas e memoria ANTES de subir
	@bash scripts/verificar.sh

subir: .liga.lock liga-aviso  ## sobe o banco e o JupyterLab, e carrega o DW na primeira vez
	$(DC) up -d
	@echo "aguardando os containers ficarem prontos..."
	@bash scripts/esperar.sh
	@$(NO_JUPYTER) bash carga/carregar.sh
	@echo ""
	@echo "  Tudo no ar. Abra o JupyterLab: http://localhost:$${PORTA_JUPYTER:-8899}"
	@echo "  Primeira vez? Continue em trilha/01_conhecer_o_dw/README.md"
	@echo "  Voltando?     make status mostra onde voce parou"
	@echo ""

carregar:    ## carrega o DW (args=--limpar apaga TUDO e carrega de novo)
	@bash scripts/esperar.sh
	@$(NO_JUPYTER) bash carga/carregar.sh $(args)

status:      ## onde eu parei? os servicos e o que ja foi feito em cada etapa
	@bash scripts/status.sh

derruba:     ## para os containers (MANTEM os dados e o seu trabalho)
	$(DC) down

limpar:      ## para tudo e APAGA o banco (os notebooks continuam na pasta)
	@SIM=$(SIM) bash scripts/limpar.sh

logs:        ## segue os logs de um servico (make logs s=jupyter)
	$(DC) logs -f $(s)

consertar:   ## recria os containers (NAO apaga os dados)
	$(DC) up -d --force-recreate
	@bash scripts/esperar.sh

diagnostico: ## junta tudo que o instrutor precisa para te ajudar
	@bash scripts/diagnostico.sh

# --------------------------------------------------------------- trabalho
jupyter:     ## mostra o endereco do JupyterLab
	@echo "  http://localhost:$${PORTA_JUPYTER:-8899}"

psql:        ## abre o psql no Data Warehouse (saia com \q)
	@docker exec -it modelagem_ds_postgres $(PSQL)

sql:         ## roda um arquivo .sql no DW (make sql f=caminho.sql)
	@test -n "$(f)" || (echo "uso: make sql f=caminho/do/arquivo.sql" && exit 1)
	@$(NO_JUPYTER) psql -v ON_ERROR_STOP=1 -f $(f)

# ---------------------------------------------------------------- provas
conferir:    ## fiz certo? uma etapa (e=3), uma tabela (t=fs_cliente) ou um chamado (c=j1)
	@if [ -n "$(e)" ]; then \
	   bash scripts/conferir.sh "$(e)"; \
	 elif [ -n "$(c)" ]; then \
	   bash scripts/cenario.sh conferir "$(c)"; \
	 else \
	   bash scripts/esperar.sh && $(NO_JUPYTER) python -m liga.conferir $(t); \
	 fi

progresso:   ## o seu placar: o que ja esta pronto na trilha
	@bash scripts/esperar.sh
	@$(NO_JUPYTER) python -m liga.progresso

avaliar:     ## treina um modelo na tabela e compara notebook x producao (t=legado|fraude)
	@bash scripts/esperar.sh
	@$(NO_JUPYTER) python -m liga.avaliar $(t)

gabarito:    ## aplica a RESPOSTA de uma tabela (make gabarito t=fs_cliente)
	@test -n "$(t)" || (echo "uso: make gabarito t=<tabela>" && exit 1)
	@$(NO_JUPYTER) python -m liga.gabarito $(t)

refazer:     ## apaga uma tabela sua para refazer do zero (make refazer t=fs_cliente)
	@test -n "$(t)" || (echo "uso: make refazer t=<tabela>" && exit 1)
	@$(NO_JUPYTER) psql -q -c "DROP TABLE IF EXISTS analytics.$(t) CASCADE" && echo "analytics.$(t) apagada."

# ---------------------------------------------------------------- chamados do dia a dia
cenario:     ## abre um chamado do dia a dia (make cenario c=j1); c=0 desfaz os abertos
	@test -n "$(c)" || (echo "uso: make cenario c=j1   (c=0 desfaz os abertos; a lista: make cenarios)" && exit 1)
	@bash scripts/cenario.sh abrir "$(c)"

dica:        ## a proxima dica de um chamado (make dica c=j1)
	@test -n "$(c)" || (echo "uso: make dica c=j1" && exit 1)
	@bash scripts/cenario.sh dica "$(c)"

cenarios:    ## os chamados do dia a dia: abertos, resolvidos e as dicas vistas
	@bash scripts/cenario.sh listar

testar-trilha: ## (manutencao) executa todos os notebooks, em ordem, e confere
	@$(NO_JUPYTER) python tests/testar_trilha.py $(args)

testar-cenarios: ## (manutencao) abre, reprova e desfaz cada chamado; s=PASTA testa tambem as solucoes
	@bash scripts/esperar.sh
	@rm -rf saida/solucoes; if [ -n "$(s)" ]; then mkdir -p saida && cp -r "$(s)" saida/solucoes; fi
	@$(NO_JUPYTER) python tests/testar_cenarios.py $(if $(s),--solucoes saida/solucoes); r=$$?; rm -rf saida/solucoes; exit $$r


# ---------------------------------------------------------------- provas publicas
testar-docs: ## (manutencao) confere docs, links, make e a familia de imagens
	@$(NO_JUPYTER) python tests/conferir_docs.py
	@python3 checar_familia.py .
	@$(MAKE) --no-print-directory conferir-videos

# Guarda: a prova publica apaga e refaz o seu trabalho (chamados/) para testar do zero.
# So roda no CI (CI=true) ou com SIM=1; sem isso explica e sai sem apagar nada.
guarda-apagar:
	@if [ "$${CI:-}" = "true" ] || [ "$(SIM)" = "1" ]; then exit 0; fi; \
	  echo "Esta prova apaga e refaz chamados/."; \
	  echo "Nada foi apagado. Rode só numa cópia de teste, com SIM=1 (make testar-sem-solucao SIM=1)."; \
	  exit 1

testar-sem-solucao: guarda-apagar ## (prova publica) etapas e chamados reprovam sem solucao + docs
	@$(MAKE) --no-print-directory subir
	@$(NO_JUPYTER) python tests/testar_sem_solucao.py
	@$(MAKE) --no-print-directory testar-cenarios
	@$(MAKE) --no-print-directory testar-docs

testar-com-solucao: subir ## (prova privada) aplica SOLUCOES=<pasta>: solucoes aprovam, erradas reprovam
	@test -n "$(SOLUCOES)" || { echo "uso: make testar-com-solucao SOLUCOES=<pasta>"; exit 1; }
	@test -d "$(SOLUCOES)" || { echo "A pasta de soluções não existe: $(SOLUCOES)"; exit 1; }
	@$(MAKE) --no-print-directory testar-trilha
	@$(MAKE) --no-print-directory testar-cenarios s=$(SOLUCOES)
	@$(MAKE) --no-print-directory testar-docs
