# -*- coding: utf-8 -*-
"""
Executa os notebooks da trilha, em ordem, do jeito que o aluno faria.

Ferramenta de quem MANTEM o repositorio:

    make testar-com-solucao SOLUCOES=<pasta>  (apaga o que o aluno fez e roda tudo;
                                               a trilha inteira so na prova privada)
    make testar-trilha args=--salvar          (grava os notebooks executados em saida/)
    make testar-trilha args="--notebook 03"   (roda SO o notebook 03, sem apagar nada:
                                               e o que o tests/seguir_trilha.py usa no
                                               lugar dos cliques do aluno, etapa por etapa)

Os notebooks originais NAO sao alterados (o aluno os recebe sem saida).
Falha se qualquer celula der erro ou se alguma conferencia nao fechar.
"""
import glob
import os
import sys
import time

import nbformat
from nbconvert.preprocessors import ExecutePreprocessor

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, RAIZ)

from liga.banco import R, V, F, C, executar        # noqa: E402
from liga.conferir import conferiu                 # noqa: E402


def rodar(caminho, salvar):
    """Executa um notebook inteiro. Devolve True se nenhuma celula deu erro."""
    nome = os.path.basename(caminho)
    inicio = time.time()
    nb = nbformat.read(caminho, as_version=4)
    ep = ExecutePreprocessor(timeout=600, kernel_name="python3")
    try:
        ep.preprocess(nb, {"metadata": {"path": os.path.join(RAIZ, "notebooks")}})
    except Exception as e:                      # noqa: BLE001
        print("%s❌ %s quebrou:%s\n%s" % (R, nome, F, str(e)[-1500:]))
        return False
    print("  %s✅%s %-28s %s(%.0fs)%s" % (V, F, nome, C, time.time() - inicio, F))
    if salvar:
        os.makedirs(os.path.join(RAIZ, "saida"), exist_ok=True)
        nbformat.write(nb, os.path.join(RAIZ, "saida", nome))
    return True


def main():
    salvar = "--salvar" in sys.argv

    # um notebook so, sem apagar nada: a etapa N em cima do que as anteriores deixaram
    if "--notebook" in sys.argv:
        prefixo = sys.argv[sys.argv.index("--notebook") + 1:][:1]
        achados = sorted(glob.glob(os.path.join(RAIZ, "notebooks", "%s*.ipynb" % (prefixo[0] if prefixo else "?"))))
        if len(achados) != 1:
            print("uso: make testar-trilha args=\"--notebook 03\"   (o número do notebook, de 01 a 11)")
            return 2
        return 0 if rodar(achados[0], salvar) else 1

    if not os.path.exists(os.path.join(RAIZ, "liga", "gabarito.py")):
        print("A trilha inteira só roda na prova privada: make testar-com-solucao SOLUCOES=<pasta>")
        return 2
    print("Limpando o trabalho do aluno (schemas analytics, legado e referencia)...")
    executar("DROP SCHEMA IF EXISTS analytics CASCADE; DROP SCHEMA IF EXISTS legado CASCADE; "
             "DROP SCHEMA IF EXISTS referencia CASCADE; CREATE SCHEMA analytics; CREATE SCHEMA legado; "
             "CREATE SCHEMA referencia;", mostrar=False)
    for caminho in sorted(glob.glob(os.path.join(RAIZ, "notebooks", "*.ipynb"))):
        if not rodar(caminho, salvar):
            return 1
    print()
    # a etapa 11 entrega a consulta da IA com o defeito de proposito e o aluno a
    # corrige na mao; aqui a prova privada aplica a correcao antes de conferir
    from liga import gabarito
    gabarito.aplicar("ds_receita_uf")
    ok = conferiu("todas")
    print(("%s✅ Trilha executada e todas as tabelas conferidas.%s" if ok
           else "%s❌ Alguma tabela não conferiu.%s") % (V if ok else R, F))
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
