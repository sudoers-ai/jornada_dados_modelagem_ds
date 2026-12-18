# -*- coding: utf-8 -*-
"""
Os chamados do dia a dia: um problema de verdade, criado no seu ambiente.

    make cenario c=j1     abre o chamado j1 (cria o problema e mostra o pedido)
    make dica c=j1        a proxima dica (sao 3: onde olhar, o que esta errado, como resolver)
    make conferir c=j1    resolveu? sem estragar o resto?
    make cenarios         os chamados: abertos, resolvidos e as dicas vistas
    make cenario c=0      desfaz os chamados abertos (os seus arquivos ficam)

Cada chamado e uma pasta em cenarios/<c>/:

    chamado.md            o pedido: "# Titulo" e "**De:** quem pediu"
    dica1.md a dica3.md   as dicas
    consulta.sql          o problema: vira chamados/<c>.sql, o arquivo que o aluno corrige
    desfazer.sql          apaga o que o chamado criou
    conferir.sql          devolve linhas (ok, texto): o que precisa estar certo.
                          As linhas "-- objeto: schema.nome" dizem o que tem que existir.

O repositorio nao sabe do placar: o relogio e o placar sao do app (Jornada).
O estado fica em .cenarios.json (fora do git).
"""
import datetime
import json
import os
import re
import shutil
import sys

from liga.banco import RAIZ, V, A, R, C, N, F, conexao

PASTA = os.path.join(RAIZ, "cenarios")
TRABALHO = os.path.join(RAIZ, "chamados")
ESTADO = os.path.join(RAIZ, ".cenarios.json")
ORDEM = ["j1", "j2", "j3", "p1", "p2", "p3", "s1", "s2", "s3"]
NIVEIS = [("j", "🟢 Júnior"), ("p", "🟡 Pleno"), ("s", "🔴 Sênior")]
DICAS = 3


# ------------------------------------------------------------------ arquivos
def existentes():
    return [c for c in ORDEM if os.path.isfile(os.path.join(PASTA, c, "chamado.md"))]


def ler(c, nome):
    with open(os.path.join(PASTA, c, nome), encoding="utf-8") as f:
        return f.read()


def titulo(c):
    return next((l[2:].strip() for l in ler(c, "chamado.md").splitlines() if l.startswith("# ")), c)


def para_terminal(md):
    """Markdown simples, legivel no terminal."""
    linhas = []
    for l in md.strip().splitlines():
        if re.match(r"^\s*<!--.*-->\s*$", l):  # marcador HTML (ex.: dos videos): so o GitHub mostra
            continue
        if l.startswith("# "):
            l = N + l[2:].strip() + F
        elif l.startswith("## "):
            l = N + l[3:].strip() + F
        elif l.startswith(">"):
            l = C + "│" + F + l[1:]
        l = re.sub(r"\*\*(.+?)\*\*", N + r"\1" + F, l)
        l = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", l)
        linhas.append("  " + l.replace(chr(96), ""))
    return "\n".join(linhas)


def estado():
    try:
        with open(ESTADO, encoding="utf-8") as f:
            e = json.load(f)
    except (OSError, ValueError):
        e = {}
    for k in ("abertos", "resolvidos", "dicas"):
        e.setdefault(k, {})
    return e


def gravar(e):
    with open(ESTADO, "w", encoding="utf-8") as f:
        json.dump(e, f, ensure_ascii=False, indent=2)
        f.write("\n")


def agora():
    return datetime.datetime.now().replace(microsecond=0).isoformat()


def arquivo_do_aluno(c):
    return os.path.join(TRABALHO, c + ".sql")


def endereco_jupyter(c):
    return "http://localhost:%s/lab/tree/chamados/%s.sql" % (os.getenv("PORTA_JUPYTER", "8899"), c)


def desconhecido(c):
    print("%s❌ Chamado desconhecido: %s.%s Os que existem: %s" % (R, c, F, ", ".join(existentes()) or "nenhum"))
    return 1


# ------------------------------------------------------------------ banco
def executar_arquivo(cur, caminho):
    with open(caminho, encoding="utf-8") as f:
        cur.execute(f.read())


def erro_curto(e):
    return str(getattr(e, "pgerror", None) or e).strip().splitlines()[0][:200]


def checar(cur, caminho):
    """Roda um conferir.sql: devolve [(ok, texto)]."""
    with open(caminho, encoding="utf-8") as f:
        cur.execute(f.read())
    return [(bool(ok), str(texto)) for ok, texto in cur.fetchall()]


def objetos(c):
    return re.findall(r"^--\s*objeto:\s*(\S+)", ler(c, "conferir.sql"), re.M)


# ------------------------------------------------------------------ comandos
def abrir(c):
    e = estado()
    if c == "0":
        if not e["abertos"]:
            print("  Nenhum chamado aberto. Para ver todos: make cenarios")
            return 0
        con = conexao()
        try:
            cur = con.cursor()
            for x in list(e["abertos"]):
                if os.path.isfile(os.path.join(PASTA, x, "desfazer.sql")):
                    executar_arquivo(cur, os.path.join(PASTA, x, "desfazer.sql"))
        finally:
            con.close()
        print("%s✅ Desfeito(s): %s.%s Os seus arquivos em chamados/ continuam lá." % (V, ", ".join(e["abertos"]), F))
        e["abertos"] = {}
        gravar(e)
        return 0
    if c not in existentes():
        return desconhecido(c)

    os.makedirs(TRABALHO, exist_ok=True)
    destino = arquivo_do_aluno(c)
    original = ler(c, "consulta.sql")
    guardado = None
    if os.path.isfile(destino):
        with open(destino, encoding="utf-8") as f:
            if f.read() != original:
                guardado = os.path.join(TRABALHO, c + ".anterior.sql")
                shutil.copyfile(destino, guardado)
    with open(destino, "w", encoding="utf-8") as f:
        f.write(original)

    con = conexao()
    try:
        cur = con.cursor()
        cur.execute("CREATE SCHEMA IF NOT EXISTS chamados")
        executar_arquivo(cur, destino)
    except Exception as erro:                      # noqa: BLE001
        print("%s❌ Não consegui criar o chamado %s:%s %s" % (R, c, F, erro_curto(erro)))
        print("   O Data Warehouse está carregado? Veja com: make status")
        return 1
    finally:
        con.close()

    e["abertos"][c] = agora()
    e["resolvidos"].pop(c, None)
    gravar(e)
    print()
    print(para_terminal(ler(c, "chamado.md")))
    print()
    print("  %s📂 O seu arquivo:%s chamados/%s.sql  %s(%s)%s" % (N, F, c, C, endereco_jupyter(c), F))
    if guardado:
        print("  %s   A versão que você tinha ficou em chamados/%s.anterior.sql%s" % (C, c, F))
    print("  %s▶️  Recriar a view:%s make sql f=chamados/%s.sql" % (N, F, c))
    print("  %s✅ Conferir:%s       make conferir c=%s" % (N, F, c))
    print("  %s💡 Travou?%s         make dica c=%s" % (N, F, c))
    print()
    print("%s✅ Chamado %s aberto.%s" % (V, c, F))
    return 0


def dica(c):
    if c not in existentes():
        return desconhecido(c)
    e = estado()
    if c not in e["abertos"] and c not in e["resolvidos"]:
        print("%s❌ Abra o chamado primeiro:%s make cenario c=%s" % (R, F, c))
        return 1
    vistas = int(e["dicas"].get(c) or 0)
    if vistas >= DICAS:
        print("  Você já viu as %d dicas. Aqui estão de novo:\n" % DICAS)
        for n in range(1, DICAS + 1):
            print(para_terminal(ler(c, "dica%d.md" % n)) + "\n")
        return 0
    n = vistas + 1
    print()
    print(para_terminal(ler(c, "dica%d.md" % n)))
    print()
    e["dicas"][c] = n
    gravar(e)
    resto = DICAS - n
    print("  %s(dica %d de %d%s)%s" % (C, n, DICAS, "; a próxima: make dica c=%s" % c if resto else "", F))
    return 0


def listar():
    e = estado()
    tem = existentes()
    print()
    print("  %sChamados do dia a dia%s  %s(abra um com: make cenario c=j1)%s" % (N, F, C, F))
    for letra, nome in NIVEIS:
        deste = [c for c in tem if c[0] == letra]
        print()
        if not deste:
            print("  %s  %s(ainda não chegaram)%s" % (nome, C, F))
            continue
        print("  " + nome)
        for c in deste:
            if c in e["resolvidos"]:
                situacao = V + "✅ resolvido" + F
            elif c in e["abertos"]:
                situacao = A + "⏳ aberto" + F
            else:
                situacao = C + "—" + F
            d = int(e["dicas"].get(c) or 0)
            dicas = (" · %d dica%s" % (d, "s" if d > 1 else "")) if d else ""
            print("    %s  %-62s %s%s" % (c, titulo(c)[:62], situacao, dicas))
    print()
    return 0


def conferir(c):
    if c not in existentes():
        return desconhecido(c)
    e = estado()
    if c not in e["abertos"]:
        print("%s❌ O chamado %s não está aberto. Abra com: make cenario c=%s%s" % (R, c, c, F))
        return 1
    con = conexao()
    try:
        cur = con.cursor()
        falhas = [t for ok, t in checar(cur, os.path.join(PASTA, "guarda.sql")) if not ok]
        if falhas:
            for t in falhas:
                print("  %s❌%s %s" % (R, F, t))
            print("%s❌ Os dados do DW mudaram: o chamado se resolve na consulta, sem mexer nas tabelas.%s" % (R, F))
            return 1
        for obj in objetos(c):
            cur.execute("SELECT to_regclass(%s)", (obj,))
            if cur.fetchone()[0] is None:
                print("%s❌ %s não existe. Recrie com o seu arquivo: make sql f=chamados/%s.sql%s" % (R, obj, c, F))
                return 1
        try:
            linhas = checar(cur, os.path.join(PASTA, c, "conferir.sql"))
        except Exception as erro:                  # noqa: BLE001
            print("  %s%s%s" % (C, erro_curto(erro), F))
            print("%s❌ Não consegui ler a sua view: ela precisa ter as mesmas colunas do arquivo original.%s" % (R, F))
            return 1
    finally:
        con.close()

    print()
    print("  %s%s%s — %s" % (N, c, F, titulo(c)))
    for ok, texto in linhas:
        print("  %s %s" % (V + "✅" + F if ok else R + "❌" + F, texto))
    print()
    ruins = [t for ok, t in linhas if not ok]
    if ruins:
        print("%s❌ Ainda não: %s%s" % (R, ruins[0], F))
        return 1
    e["resolvidos"][c] = agora()
    gravar(e)
    print("%s✅ Chamado %s resolvido.%s" % (V, c, F))
    return 0


def main(args):
    cmd, c = (args + ["", ""])[:2]
    c = c.strip().lower()
    if cmd == "abrir" and c:
        return abrir(c)
    if cmd == "dica" and c:
        return dica(c)
    if cmd == "conferir" and c:
        return conferir(c)
    if cmd == "listar":
        return listar()
    print("uso: python -m liga.cenarios abrir|dica|conferir <c> | listar")
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
