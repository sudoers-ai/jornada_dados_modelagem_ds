#!/usr/bin/env bash
# ==========================================================================
# make conferir e=N - "fiz certo?"
#
# Confere UMA etapa da trilha, item por item, olhando o ESTADO do ambiente
# (as tabelas no banco, os notebooks na pasta), e nao o que voce digitou.
# Nao mexe no seu trabalho. Cada ❌ diz o que resolve.
#
#   scripts/conferir.sh 0   ambiente               (README.md)
#   scripts/conferir.sh 1   conhecer o DW          (trilha/01_conhecer_o_dw)
#   scripts/conferir.sh 2   o notebook herdado     (trilha/02_notebook_herdado)
#   scripts/conferir.sh 3   feature table          (trilha/03_feature_table)
#   scripts/conferir.sh 4   tabela de treino       (trilha/04_tabela_de_treino)
#   scripts/conferir.sh 5   painel cliente x mes   (trilha/05_painel)
#   scripts/conferir.sh 6   serie temporal         (trilha/06_serie_temporal)
#   scripts/conferir.sh 7   rotulo por regra       (trilha/07_rotulo_por_regra)
#
# As conferencias em si estao em liga/trilha.py. Para conferir UMA TABELA,
# o comando continua sendo:  make conferir t=fs_cliente
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh

e="${1:-}"
case "$e" in
  [0-7]) ;;
  *)
    echo "uso: make conferir e=N   (N é a etapa, de 0 a 7)"
    echo "     0 ambiente | 1 conhecer o DW | 2 notebook herdado | 3 feature table"
    echo "     4 tabela de treino | 5 painel | 6 série temporal | 7 rótulo por regra"
    echo "     Para conferir uma tabela só: make conferir t=fs_cliente"
    echo "     Para conferir um chamado:    make conferir c=j1"
    exit 1 ;;
esac

exigir_no_ar || exit 1

# o estado de cada servico, no formato servico=estado,servico=estado
estados=""
for s in $SERVICOS; do estados="$estados${estados:+,}$s=$(saude "$s")"; done

no_jupyter python -m liga.trilha conferir "$e" "$estados"
