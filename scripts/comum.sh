#!/usr/bin/env bash
# Cores e funcoes usadas pelo status.sh e pelo conferir.sh.
# Tudo aqui so LE o ambiente: nenhum container e criado, parado ou alterado.
V="\033[92m"; A="\033[93m"; R="\033[91m"; C="\033[90m"; N="\033[1m"; F="\033[0m"

# a porta do JupyterLab pode ter sido trocada no .env
[ -f .env ] && set -a && . ./.env && set +a
PORTA_JUPYTER="${PORTA_JUPYTER:-8899}"

# servico (o nome usado em `make logs s=NOME`) e o container dele
SERVICOS="postgres jupyter"
container() { echo "modelagem_ds_$1"; }

# estado de um servico: healthy (pronto), starting (iniciando), exited
# (parado), ausente (nunca foi criado)...
saude() {
  local e
  e=$(docker inspect -f '{{if .State.Health}}{{if eq .State.Status "running"}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}{{else}}{{.State.Status}}{{end}}' "$(container "$1")" 2>/dev/null | tr -d '[:space:]')
  echo "${e:-ausente}"
}

# roda um modulo Python dentro do container do Jupyter (o mesmo do make progresso)
no_jupyter() { docker compose exec -T -e PORTA_JUPYTER="$PORTA_JUPYTER" jupyter "$@"; }
