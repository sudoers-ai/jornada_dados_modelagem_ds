#!/usr/bin/env bash
# ==========================================================================
# make cenario c=j1 | make dica c=j1 | make cenarios | make conferir c=j1
#
# Os chamados do dia a dia. O trabalho fica em liga/cenarios.py, que roda
# dentro do container do Jupyter (o mesmo do make conferir).
# ==========================================================================
set -uo pipefail
cd "$(dirname "$0")/.." && . scripts/comum.sh

exigir_no_ar || exit 1
no_jupyter python -m liga.cenarios "$@"
