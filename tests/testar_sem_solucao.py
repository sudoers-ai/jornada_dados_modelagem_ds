# -*- coding: utf-8 -*-
"""
Prova publica: logo apos a carga, SEM o aluno fazer nada, as etapas que CONTAM
reprovam (as tabelas do aluno ainda nao existem) e nenhuma solucao vazou para
o repositorio. Imprime so o nome do item e ok/reprovado - nunca a solucao.

    python tests/testar_sem_solucao.py
"""
import os
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, RAIZ)

from liga.banco import conexao          # noqa: E402
from liga.progresso import ETAPAS       # noqa: E402


def main():
    cur = conexao().cursor()
    falhou = 0
    for n, _nome, alvo, cat in ETAPAS:
        if cat != "conta" or not alvo:
            continue
        cur.execute("SELECT to_regclass('analytics.%s') IS NOT NULL" % alvo)
        existe = cur.fetchone()[0]
        if existe:
            print("  X    etapa %d: analytics.%s existe sem solucao (vazou?)" % (n, alvo))
            falhou = 1
        else:
            print("  ok   etapa %d reprova sem solucao" % n)
    return falhou


if __name__ == "__main__":
    raise SystemExit(main())
