#!/usr/bin/env bash
# ==========================================================================
# Confere que o CADASTRO BASE carregado no transacional bate, byte a byte, com
# o momento congelado da Liga (categorias, produtos e pessoas). Todo o resto
# do banco e derivado deste cadastro pelo gerador e pelo ETL. Roda dentro do
# container jupyter (o alvo make conferir-momento cuida disso).
# Sai != 0 se algo diverge.
# ==========================================================================
set -euo pipefail
cd "$(dirname "$0")/.."
MOM="/momento/${MOMENTO:?defina MOMENTO}"
test -d "$MOM" || { echo "  momento nao encontrado em $MOM"; exit 1; }
PSQL="psql -tAqX -h ${PGHOST:-postgres} -U ${PGUSER:-sudoers} -d liga_sudoers"
falhou=0
conf() {  # $1 rotulo  $2 arquivo-do-momento  $3 consulta
  local esp got
  esp=$(sort "$MOM/$2" | sha256sum | cut -d' ' -f1)
  got=$($PSQL -c "\\copy ($3) TO STDOUT WITH (FORMAT csv)" | sort | sha256sum | cut -d' ' -f1)
  if [ "$esp" = "$got" ]; then echo "  ok   $1"; else echo "  X    $1 (o banco nao bate com o momento)"; falhou=1; fi
}
conf "categorias" categorias.csv "SELECT id, descricao FROM public.categorias ORDER BY id"
conf "produtos"   produtos.csv   "SELECT id, id_categoria, descricao, valor_unit FROM public.produtos ORDER BY id"
conf "pessoas"    pessoas.csv    "SELECT id, nome, sexo, dt_nasc FROM public.pessoas ORDER BY id"
exit $falhou
