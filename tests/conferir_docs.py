# -*- coding: utf-8 -*-
"""
Confere se a documentacao, os notebooks e o SQL de referencia dizem a MESMA coisa.

Ferramenta de quem MANTEM o repositorio. Roda sem banco e sem Docker:

    python3 tests/conferir_docs.py

O que e conferido:
  1. todo link relativo e toda imagem citada nos .md e nos notebooks existe;
  2. todo `make <alvo>` citado existe no Makefile;
  3. todo `t=<tabela>` citado e uma tabela (ou avaliacao) que existe, e todo
     `e=<etapa>` citado e uma etapa da trilha (0 a 7);
  4. cada notebook traz, na celula de construcao, o SQL IGUAL ao de modelagem/referencia/;
  5. os notebooks estao em dia com as fontes em scripts/notebooks/;
  6. os notebooks estao SEM saida: o aluno os recebe limpos, e o
     `make status` usa as celulas rodadas do notebook 01 para marcar a etapa 1.
  7. o atalho do gabarito (alvo, script e oferta) nao voltou ao publico.
"""
import json
import os
import re
import sys
from urllib.parse import unquote

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
V, R, F = "\033[92m", "\033[91m", "\033[0m"
erros = []
IGNORAR_PASTAS = {".git", "saida", "node_modules", ".ipynb_checkpoints"}


def ler(caminho):
    with open(os.path.join(RAIZ, caminho), encoding="utf-8") as fh:
        return fh.read()


def arquivos(ext):
    for raiz, pastas, nomes in os.walk(RAIZ):
        pastas[:] = [p for p in pastas if p not in IGNORAR_PASTAS]
        for n in nomes:
            if n.endswith(ext):
                yield os.path.relpath(os.path.join(raiz, n), RAIZ)


def textos():
    """(arquivo, texto) dos .md e das celulas markdown dos notebooks."""
    for md in arquivos(".md"):
        yield md, ler(md)
    for nb in arquivos(".ipynb"):
        cel = json.loads(ler(nb))["cells"]
        yield nb, "\n".join("".join(c["source"]) for c in cel if c["cell_type"] == "markdown")


def normalizar(sql):
    sql = re.sub(r"--[^\n]*", "", sql)
    return re.sub(r"\s+", " ", sql).strip().lower()


# 1. links e imagens -------------------------------------------------------
n_links = 0
for arq, texto in textos():
    sem_codigo = re.sub(r"```.*?```", "", texto, flags=re.S)
    for alvo in re.findall(r"\]\(([^)\s]+)", sem_codigo):
        if re.match(r"(https?|mailto):", alvo) or alvo.startswith("#"):
            continue
        caminho = unquote(alvo.split("#")[0])
        destino = os.path.normpath(os.path.join(RAIZ, os.path.dirname(arq), caminho))
        n_links += 1
        if not os.path.exists(destino):
            erros.append("%s: link quebrado -> %s" % (arq, alvo))

# 2 e 3. comandos make e tabelas ------------------------------------------
_mk = ler("Makefile") + ("\n" + ler("liga.mk") if os.path.exists(os.path.join(RAIZ, "liga.mk")) else "")
alvos_make = set(re.findall(r"^([a-zA-Z0-9_-]+):", _mk, re.M))
sys.path.insert(0, RAIZ)
TABELAS = set(re.findall(r'^\s+"(\w+)":\s+\(\d', ler("liga/contrato.py"), re.M))
VALIDOS_T = TABELAS | {"legado", "fraude", "<tabela>"}
ETAPAS = {str(n) for n in range(0, 1 + len([p for p in os.listdir(os.path.join(RAIZ, "trilha"))
                                             if re.match(r"\d\d_", p)]))} | {"N"}
n_make = 0
for arq, texto in textos():
    for alvo, resto in re.findall(r"\bmake ([a-z][a-z0-9_-]*)([^\n`|]*)", texto):
        if alvo in ("command", "git"):     # "make: command not found", "apt install make git"
            continue
        n_make += 1
        if alvo not in alvos_make:
            erros.append("%s: `make %s` nao existe no Makefile" % (arq, alvo))
        for t in re.findall(r"\bt=([\w<>]+)", resto):
            if t not in VALIDOS_T:
                erros.append("%s: `make %s t=%s`: tabela desconhecida" % (arq, alvo, t))
        if alvo == "conferir":
            for e in re.findall(r"\be=(\w+)", resto):
                if e not in ETAPAS:
                    erros.append("%s: `make conferir e=%s`: a trilha vai da etapa 0 a %d"
                                 % (arq, e, len(ETAPAS) - 2))

# 4. o SQL do notebook e o da referencia -----------------------------------
n_ref = 0
for fonte in sorted(arquivos(".txt")):
    if not fonte.startswith(os.path.join("scripts", "notebooks")):
        continue
    for ref in re.findall(r"^@referencia (\S+)", ler(fonte), re.M):
        nb = os.path.join("notebooks", os.path.basename(fonte).replace(".txt", ".ipynb"))
        codigo = "\n".join("".join(c["source"]) for c in json.loads(ler(nb))["cells"]
                           if c["cell_type"] == "code")
        n_ref += 1
        if normalizar(ler(os.path.join("modelagem", "referencia", ref))) not in normalizar(codigo):
            erros.append("%s: o SQL nao e igual a modelagem/referencia/%s (rode scripts/gerar_notebooks.py)"
                         % (nb, ref))

# 5. notebooks em dia com as fontes ----------------------------------------
n_nb = 0
for fonte in sorted(arquivos(".txt")):
    if not fonte.startswith(os.path.join("scripts", "notebooks")):
        continue
    nb = os.path.join("notebooks", os.path.basename(fonte).replace(".txt", ".ipynb"))
    n_nb += 1
    if not os.path.exists(os.path.join(RAIZ, nb)):
        erros.append("%s: falta o notebook (rode scripts/gerar_notebooks.py)" % nb)
        continue
    md_fonte = [b.strip() for b in re.split(r"^=== \w+\n", ler(fonte), flags=re.M)[1:]]
    cel = ["".join(c["source"]).strip() for c in json.loads(ler(nb))["cells"]]
    for bloco in md_fonte:
        if bloco.startswith("@referencia"):
            continue
        if bloco not in cel:
            erros.append("%s: desatualizado em relacao a %s (rode scripts/gerar_notebooks.py)" % (nb, fonte))
            break

# 6. notebooks sem saida ----------------------------------------------------
for nb in sorted(arquivos(".ipynb")):
    if not nb.startswith("notebooks" + os.sep):
        continue
    rodadas = [c for c in json.loads(ler(nb))["cells"]
               if c["cell_type"] == "code" and (c.get("execution_count") or c.get("outputs"))]
    if rodadas:
        erros.append("%s: tem %d celula(s) com saida. O aluno recebe os notebooks limpos: "
                     "git checkout %s (ou rode scripts/gerar_notebooks.py)" % (nb, len(rodadas), nb))

# 7. o atalho do gabarito e privado: nem o alvo, nem o script, nem a oferta voltam -----
# (modelagem/referencia/ fica: a conferencia monta a referencia a partir dela)
for c in ("liga/gabarito.py", "scripts/gabarito.sh"):
    if os.path.exists(os.path.join(RAIZ, c)):
        erros.append("%s: arquivo de gabarito no publico" % c)
for alvo in re.findall(r"^(gabarito[\w-]*):", ler("Makefile"), re.M):
    erros.append("Makefile: o alvo `make %s` voltou ao publico" % alvo)
for ext in (".md", ".py", ".sh", ".txt", ".ipynb"):
    for c in arquivos(ext):
        if not c.startswith(("tests" + os.sep, "carga" + os.sep)) and "make gabarito" in ler(c):
            erros.append("%s: oferece `make gabarito`" % c)

print("links: %d   comandos make: %d   referências: %d   notebooks: %d" % (n_links, n_make, n_ref, n_nb))
if erros:
    for e in erros:
        print("%s❌%s %s" % (R, F, e))
    print("%s%d problema(s).%s" % (R, len(erros), F))
    sys.exit(1)
print("%s✅ Documentação, notebooks e referências consistentes.%s" % (V, F))
