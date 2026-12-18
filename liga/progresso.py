# -*- coding: utf-8 -*-
"""O seu placar na trilha:  make progresso  ou  progresso()"""
from liga import contrato
from liga.banco import C, F, N, V, A, valor
from liga.conferir import conferiu

# categoria: "conta" (vale para a trilha completa), "extra" (opcional, aprofunda)
# ou "base" (leitura e investigação, feitas por todos antes de construir)
ETAPAS = [
    (1, "Conhecer o DW", None, "base"),
    (2, "O notebook herdado", "legado", "base"),
    (3, "Feature table do cliente", "fs_cliente", "conta"),
    (4, "Tabela de treino do antifraude", "ds_pedido_fraude", "conta"),
    (5, "Painel cliente × mês", "ds_cliente_mes", "extra"),
    (6, "Série temporal do peso", "ds_peso_dia", "extra"),
    (7, "Rótulo por regra: entregas", "ds_entrega", "extra"),
    (8, "JSON e arrays: a cesta", "fs_pedido_cesta", "conta"),
    (9, "Coorte e funil", "ds_coorte", "conta"),
    (10, "Camada de métricas", "ds_metricas_mes", "conta"),
    (11, "Conferência de consulta por IA", "ds_receita_uf", "conta"),
]


def progresso():
    feitas = 0
    print()
    print("%sO seu placar%s" % (N, F))
    print()
    for n, nome, alvo, cat in ETAPAS:
        if alvo is None:
            estado, ok = "%s(leitura)%s" % (C, F), None
        elif alvo == "legado":
            ok = bool(valor("SELECT to_regclass('legado.dataset_fraude') IS NOT NULL"))
            estado = "%s✅ investigado%s" % (V, F) if ok else "%s⏳ falta rodar o notebook%s" % (A, F)
        else:
            existe = bool(valor("SELECT to_regclass('analytics.%s') IS NOT NULL" % alvo))
            ok = existe and conferiu(alvo)
            if ok:
                estado = "%s✅ analytics.%s conferida%s" % (V, alvo, F)
            elif existe:
                estado = "%s⚠️  analytics.%s com pendências: make conferir t=%s%s" % (A, alvo, alvo, F)
            else:
                estado = "%s⏳ a fazer%s" % (C, F)
        if ok and cat == "conta":
            feitas += 1
        rotulo = nome + (" (extra)" if cat == "extra" else "")
        print("  Etapa %d  %-34s %s" % (n, rotulo, estado))
    total = len([e for e in ETAPAS if e[3] == "conta"])
    barra = "█" * feitas + "░" * (total - feitas)
    print()
    print("  %s  %d de %d etapas com prova concluídas" % (barra, feitas, total))
    if feitas == total:
        print("  %s🏁 Trilha completa. Siga para os desafios: desafios/desafios.md%s" % (V, F))
    print()


if __name__ == "__main__":
    progresso()
