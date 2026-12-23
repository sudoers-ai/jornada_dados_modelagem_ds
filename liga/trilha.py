# -*- coding: utf-8 -*-
"""
Onde eu parei? Fiz certo?

    python -m liga.trilha status          -> make status
        O resumo de cada etapa da trilha: o que ja esta feito e qual e a
        proxima etapa (com o roteiro e o notebook a abrir).

    python -m liga.trilha conferir N      -> make conferir e=N
        O detalhe de UMA etapa (0 a 7), item por item. Cada ❌ diz, entre
        parenteses ou na linha de baixo, o que resolve.

Os dois olham o ESTADO do ambiente (as tabelas no banco, os notebooks na
pasta), e nao o que voce digitou. Nenhum deles mexe no seu trabalho: o
schema `analytics` e os notebooks so sao lidos.

Este modulo nao inventa regra nova. As etapas 3 a 11 usam a mesma conferencia
do `make conferir t=<tabela>` (liga/conferir.py), e a lista de etapas e a do
placar (liga/progresso.py).
"""
import glob
import json
import os
import re
import sys
import urllib.request

import psycopg2

from liga import contrato
from liga.banco import A, C, F, N, R, RAIZ, V, conexao
from liga.conferir import examinar
from liga.progresso import ETAPAS as PLACAR

SERVICOS = ("postgres", "jupyter")
DESAFIOS = "desafios/desafios.md"
PORTA_JUPYTER = os.getenv("PORTA_JUPYTER") or "8899"
JUPYTER = "http://localhost:%s" % PORTA_JUPYTER

# nome curto de cada etapa, para a coluna do `make status`
CURTO = {0: "ambiente", 1: "conhecer o DW", 2: "notebook herdado", 3: "feature table",
         4: "tabela de treino", 5: "painel", 6: "série temporal", 7: "rótulo por regra",
         8: "JSON e arrays", 9: "coorte e funil", 10: "camada de métricas",
         11: "conferência IA"}
TITULO = {0: "Ambiente"}
TITULO.update({n: nome for n, nome, *_ in PLACAR})
TABELA = {n: alvo for n, _, alvo, _ in PLACAR if alvo and alvo != "legado"}
ULTIMA = max(TITULO)

falhas = avisos = 0


# --------------------------------------------------------------------------
# Saida
# --------------------------------------------------------------------------
def passou(texto):
    print("  %s✅%s %s" % (V, F, texto))


def falhou(texto, itens=1):
    """itens: quantas correcoes este ❌ representa."""
    global falhas
    falhas += itens
    print("  %s❌%s %s" % (R, F, texto))


def lembrete(texto):
    global avisos
    avisos += 1
    print("  %s⚠️ %s %s" % (A, F, texto))


def nota(*linhas):
    """Explicacao que nao e conferencia: nao conta como acerto nem como erro."""
    for linha in linhas:
        print("  %s%s%s" % (C, linha, F))


def detalhe(*linhas):
    for linha in linhas:
        print("       %s" % linha)


def milhar(n):
    return "{:,}".format(n).replace(",", ".")


# --------------------------------------------------------------------------
# Leitura do ambiente
# --------------------------------------------------------------------------
def roteiro(n):
    """O arquivo do roteiro da etapa: README.md (etapa 0) ou trilha/NN_.../README.md"""
    if n == 0:
        return "README.md"
    achados = sorted(glob.glob(os.path.join(RAIZ, "trilha", "%02d_*" % n, "README.md")))
    return os.path.relpath(achados[0], RAIZ) if achados else "trilha/"


def notebook(n):
    """O caminho do notebook da etapa (ou None)."""
    achados = sorted(glob.glob(os.path.join(RAIZ, "notebooks", "%02d_*.ipynb" % n)))
    return achados[0] if achados else None


def celulas_rodadas(n):
    """(rodadas, total) das celulas de codigo do notebook da etapa, como esta SALVO no disco."""
    caminho = notebook(n)
    if not caminho:
        return 0, 0
    try:
        with open(caminho, encoding="utf-8") as fh:
            celulas = json.load(fh).get("cells", [])
    except (OSError, ValueError):
        return 0, 0
    codigo = [c for c in celulas if c.get("cell_type") == "code" and "".join(c.get("source", "")).strip()]
    return len([c for c in codigo if c.get("execution_count")]), len(codigo)


def ligar():
    """Um cursor no Data Warehouse, ou None se o banco nao responde."""
    try:
        return conexao().cursor()
    except psycopg2.OperationalError:
        return None


def um(cur, consulta, parametros=None):
    cur.execute(consulta, parametros)
    return cur.fetchone()[0]


def existe(cur, tabela):
    return bool(um(cur, "SELECT to_regclass(%s) IS NOT NULL", (tabela,)))


def tabelas_do_dw():
    """As tabelas do DW recebido, lidas do modelo (modelagem/dbml/dw_recebido.dbml)."""
    with open(os.path.join(RAIZ, "modelagem", "dbml", "dw_recebido.dbml"), encoding="utf-8") as fh:
        return re.findall(r"^Table\s+(\w+)", fh.read(), re.M)


def estado_do_dw(cur):
    """(faltando, vazias, resumo): o DW recebido esta inteiro e carregado?"""
    faltando, vazias = [], []
    for t in tabelas_do_dw():
        if not existe(cur, "public." + t):
            faltando.append(t)
        elif um(cur, "SELECT count(*) FROM public.%s" % t) == 0:
            vazias.append(t)
    resumo = ""
    if not faltando and not vazias:
        cur.execute("SELECT (SELECT count(*) FROM public.fato_ciclo_pedido), "
                    "min(dt_venda)::date, max(dt_venda)::date FROM public.fato_pedidos")
        pedidos, de, ate = cur.fetchone()
        resumo = "%s pedidos, de %s a %s" % (milhar(pedidos), de, ate)
    return faltando, vazias, resumo


def jupyter_responde():
    try:
        with urllib.request.urlopen("http://localhost:8888/api", timeout=5) as resposta:
            return resposta.status == 200
    except Exception:                                   # noqa: BLE001
        return False


def legado_salvo(cur):
    """(linhas, pedidos) do dataset do notebook herdado, ou None se ele nao existe."""
    if not existe(cur, "legado.dataset_fraude"):
        return None
    try:
        cur.execute("SELECT count(*), count(DISTINCT id_pedido) FROM legado.dataset_fraude")
        return cur.fetchone()
    except psycopg2.Error:
        return um(cur, "SELECT count(*) FROM legado.dataset_fraude"), 0


# --------------------------------------------------------------------------
# As etapas
# --------------------------------------------------------------------------
def conferir_dw(cur):
    faltando, vazias, resumo = estado_do_dw(cur)
    total = len(tabelas_do_dw())
    if faltando:
        falhou("o Data Warehouse não está carregado: falta(m) %s (make carregar)" % ", ".join(faltando))
    elif vazias:
        falhou("o Data Warehouse está incompleto: sem linhas em %s (make carregar args=--limpar "
               "recarrega tudo, APAGANDO as suas tabelas)" % ", ".join(vazias))
    else:
        passou("Data Warehouse carregado: as %d tabelas do modelo (7 dimensões e 4 fatos), %s"
               % (total, resumo))


def etapa0(estados):
    # 1) os containers (o estado vem de fora: daqui de dentro nao se enxerga o Docker)
    if estados:
        if all(estados.get(s) == "healthy" for s in SERVICOS):
            passou("os 2 serviços estão prontos (healthy): %s" % ", ".join(SERVICOS))
        for s in SERVICOS:
            estado = estados.get(s, "ausente")
            if estado == "healthy":
                continue
            if estado == "starting":
                falhou("serviço %s ainda está iniciando: espere alguns segundos e confira de novo" % s)
            elif estado == "ausente":
                falhou("serviço %s não foi criado (passo 4 do README: make subir)" % s)
            else:
                falhou("serviço %s está parado (%s). Rode make subir; o motivo aparece em make logs s=%s"
                       % (s, estado, s))

    # 2) o banco responde e o DW esta carregado
    cur = ligar()
    if cur is None:
        if not estados or estados.get("postgres") == "healthy":
            falhou("o PostgreSQL não respondeu (make logs s=postgres; se precisar, make consertar)")
    else:
        conferir_dw(cur)
        faltam = [s for s in ("analytics", "legado")
                  if not um(cur, "SELECT count(*) FROM information_schema.schemata WHERE schema_name = %s", (s,))]
        if not faltam:
            passou("os schemas do seu trabalho existem: analytics (as suas tabelas) e legado (o notebook herdado)")
        else:
            falhou("falta(m) o(s) schema(s) %s (make carregar)" % ", ".join(faltam))

    # 3) o JupyterLab responde e os notebooks estao na pasta
    if jupyter_responde():
        passou("JupyterLab responde: %s" % JUPYTER)
    elif not estados or estados.get("jupyter") == "healthy":
        falhou("o JupyterLab não respondeu (make logs s=jupyter; se precisar, make consertar)")
    achados = [n for n in sorted(TITULO) if n and notebook(n)]
    if len(achados) == ULTIMA:
        passou("os %d notebooks da trilha estão na pasta notebooks/" % ULTIMA)
    else:
        falhou("falta(m) notebook(s) na pasta notebooks/: da(s) etapa(s) %s (recupere com: "
               "git checkout -- notebooks/)" % ", ".join(str(n) for n in sorted(TITULO) if n and n not in achados))


def etapa1():
    cur = ligar()
    if cur is None:
        falhou("o PostgreSQL não respondeu. Os containers estão no ar? (make status; make subir)")
        return
    conferir_dw(cur)

    rodadas, total = celulas_rodadas(1)
    nome = os.path.basename(notebook(1) or "01")
    if total and rodadas == total:
        passou("notebook %s rodado: as %d células de código têm saída" % (nome, total))
    elif rodadas:
        lembrete("notebook %s rodado em parte: %d das %d células de código têm saída "
                 "(passo 3: rode até o fim e salve com Ctrl + S)" % (nome, rodadas, total))
    else:
        lembrete("notebook %s ainda sem nenhuma célula rodada (passo 3: Shift + Enter em cada célula). "
                 "Já rodou? Salve com Ctrl + S: a conferência lê o arquivo salvo" % nome)

    print()
    nota("Esta etapa é de leitura: você não constrói nenhuma tabela, então não há prova automática.",
         "O que foi conferido acima é que o DW está inteiro e que o notebook foi rodado. O resto é",
         "com você: as perguntas de \"✅ Como saber que deu certo\", no roteiro.")


def etapa2():
    cur = ligar()
    if cur is None:
        falhou("o PostgreSQL não respondeu. Os containers estão no ar? (make status; make subir)")
        return
    salvo = legado_salvo(cur)
    if salvo is None:
        falhou("legado.dataset_fraude ainda não existe (passo 2, Parte A: rode as células do notebook 02 "
               "até a que imprime \"legado.dataset_fraude salvo\")")
        return
    linhas, pedidos = salvo
    if not linhas:
        falhou("legado.dataset_fraude existe, mas está vazio (passo 2, Parte A: rode as células de novo, "
               "desde o início)")
        return
    passou("dataset do notebook herdado salvo: legado.dataset_fraude, com %s linhas para %s pedidos"
           % (milhar(linhas), milhar(pedidos)))
    if pedidos and linhas > pedidos:
        passou("o primeiro erro já aparece aqui: %.2f linhas por pedido (o grão não é o pedido)"
               % (linhas / pedidos))

    print()
    nota("A queda do AUC em produção (Parte B) e os sete erros (Parte C) você vê rodando:",
         "make avaliar t=legado   ou a célula avaliar(\"legado\") do notebook.",
         "O ❌ no fim dessa avaliação é o resultado esperado: é a prova de que o notebook mente.")


def etapa_de_tabela(n):
    tabela = TABELA[n]
    try:
        linhas, pend = examinar(tabela)
    except psycopg2.OperationalError:
        falhou("o PostgreSQL não respondeu. Os containers estão no ar? (make status; make subir)")
        return
    global falhas
    falhas += len(pend)
    print("\n".join(linhas))
    if not pend:
        return
    print()
    for dep in contrato.TABELAS[tabela][3]:
        cur = ligar()
        if cur is not None and not existe(cur, "analytics." + dep):
            nota("Esta tabela é construída a partir de analytics.%s, que ainda não existe:" % dep,
                 "faça antes a etapa %d (%s)." % (contrato.TABELAS[dep][0], roteiro(contrato.TABELAS[dep][0])))
    nota("A conferência de uma tabela só: make conferir t=%s   (no notebook: conferir(\"%s\"))"
         % (tabela, tabela),
         "🧭 Travou? A trilha é guiada e o notebook da etapa explica o SQL; os chamados você resolve sozinho. Leia o «Se deu errado» da etapa, rode `make conferir t=%s` para ver o que falta e peça ajuda na Recepção da Liga (o grupo em que você entra pelo link que o Cogno te envia no privado ao entrar na Liga): cole essa saída e marque o Oráculo. Os colegas ajudam, e o Cogno responde com uma dica enigmática, nunca com a resposta pronta." % tabela)


# --------------------------------------------------------------------------
# make conferir e=N
# --------------------------------------------------------------------------
def cmd_conferir(n, estados):
    print()
    print("%sConferindo a etapa %d - %s%s (%s)" % (N, n, TITULO[n], F, roteiro(n)))
    print()
    if n == 0:
        etapa0(estados)
    elif n == 1:
        etapa1()
    elif n == 2:
        etapa2()
    else:
        etapa_de_tabela(n)

    seguinte = roteiro(n + 1) if n < ULTIMA else DESAFIOS
    print()
    if falhas:
        print("%s%d %s a corrigir.%s O texto de cada ❌ diz como resolver. Roteiro desta etapa: %s"
              % (R, falhas, "item" if falhas == 1 else "itens", F, roteiro(n)))
        print()
        return 1
    if avisos:
        print("%s✅ Etapa %d conferida.%s %sVeja %s acima (⚠️).%s Roteiro seguinte: %s"
              % (V, n, F, A, "o lembrete" if avisos == 1 else "os %d lembretes" % avisos, F, seguinte))
    else:
        print("%s✅ Etapa %d conferida.%s Roteiro seguinte: %s" % (V, n, F, seguinte))
    print()
    return 0


# --------------------------------------------------------------------------
# make status
# --------------------------------------------------------------------------
def marca(feito):
    return "%s✅%s" % (V, F) if feito else "%s⬜%s" % (C, F)


def item(feito, texto):
    return "%s %s" % (marca(feito), texto)


def cmd_status():
    linhas, feita = {}, {}

    cur = ligar()
    if cur is None:
        print("  %s%d %-16s%s  %s" % (N, 0, CURTO[0], F, item(False, "o banco responde")))
        print()
        print("  %sO banco precisa responder para mostrar as etapas (make conferir e=0 diz o motivo).%s"
              % (A, F))
        print()
        return 0

    faltando, vazias, resumo = estado_do_dw(cur)
    carregado = not faltando and not vazias
    linhas[0] = "   ".join([item(carregado, "DW carregado (%s)" % resumo.split(",")[0] if carregado
                                 else "DW carregado"),
                            item(jupyter_responde(), "JupyterLab responde")])
    if not carregado:
        print("  %s%d %-16s%s  %s" % (N, 0, CURTO[0], F, linhas[0]))
        print()
        print("  %s➡️  O Data Warehouse ainda não está carregado.%s Rode make carregar e, depois, make status."
              % (N, F))
        print()
        return 0

    # 1) leitura: o unico rastro e o notebook salvo com as celulas rodadas
    rodadas, total = celulas_rodadas(1)
    feita[1] = bool(total) and rodadas == total
    linhas[1] = item(feita[1], "notebook 01 rodado" if feita[1] or not rodadas
                     else "notebook 01 rodado (%d de %d células)" % (rodadas, total))

    # 2) o notebook herdado deixa o dataset dele no schema legado
    salvo = legado_salvo(cur)
    feita[2] = bool(salvo and salvo[0])
    linhas[2] = item(feita[2], "dataset do notebook herdado salvo")

    # 3 a 7) uma tabela por etapa, com a mesma conferencia do make conferir t=...
    for n, tabela in sorted(TABELA.items()):
        if not existe(cur, "analytics." + tabela):
            feita[n] = False
            linhas[n] = item(False, "analytics.%s" % tabela)
            continue
        _, pend = examinar(tabela)
        feita[n] = not pend
        if pend:
            linhas[n] = "%s⚠️  analytics.%s com %d pendência(s)%s" % (A, tabela, len(pend), F)
        else:
            linhas[n] = item(True, "analytics.%s conferida" % tabela)

    # quem ja chegou a etapa 2 ou adiante passou pela 1, mesmo sem ter salvo o notebook
    if not feita[1] and any(feita[n] for n in feita if n > 1):
        feita[1] = True
        linhas[1] = "%sficou para trás (o notebook 01 não está salvo com as células rodadas)%s" % (C, F)

    for n in sorted(linhas):
        print("  %s%d %-16s%s  %s" % (N, n, CURTO[n], F, linhas[n]))
    print()

    proxima = next((n for n in sorted(feita) if not feita[n]), None)
    if proxima is None:
        print("  %s🏁 Trilha guiada concluída.%s Agora são os desafios: %s" % (V, F, DESAFIOS))
    else:
        print("  %s➡️  Continue na etapa %d - %s%s" % (N, proxima, TITULO[proxima], F))
        print("     roteiro:  %s" % roteiro(proxima))
        print("     notebook: %s   (no JupyterLab: %s)" % (os.path.basename(notebook(proxima) or "-"), JUPYTER))
    print("  %sO detalhe de uma etapa, item por item: make conferir e=%d   (de 0 a %d)%s"
          % (C, proxima if proxima is not None else ULTIMA, ULTIMA, F))
    print()
    return 0


# --------------------------------------------------------------------------
def main():
    args = sys.argv[1:]
    if args[:1] == ["status"]:
        return cmd_status()
    if args[:1] == ["conferir"] and len(args) >= 2 and args[1].isdigit() and int(args[1]) <= ULTIMA:
        estados = dict(par.split("=", 1) for par in args[2].split(",")) if len(args) > 2 and args[2] else {}
        return cmd_conferir(int(args[1]), estados)
    print("uso: python -m liga.trilha status")
    print("     python -m liga.trilha conferir N [servico=estado,...]     (N de 0 a %d)" % ULTIMA)
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
