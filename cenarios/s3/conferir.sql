-- objeto: chamados.peso_dia
-- objeto: chamados.testes_peso_dia
-- A conferencia recarrega a chamados.peso_dia, estraga de varios jeitos (a tabela e, em
-- dois casos, a origem), roda os SEUS testes em cada um e desfaz tudo no fim: tudo
-- acontece numa transacao que nunca e confirmada. Os testes tem que passar (zero falhas)
-- nas tabelas certas e acusar (falhas > 0) nas estragadas. Uma restricao da tabela
-- (chave primaria, NOT NULL, CHECK) que recusa o estrago tambem conta como pegar.
BEGIN;

-- a carga noturna, a partir da origem como ela estiver
CREATE FUNCTION pg_temp.recarregar() RETURNS void LANGUAGE sql AS $f$
    DELETE FROM chamados.peso_dia;
    INSERT INTO chamados.peso_dia (data, transportadora, qtd_pedidos, peso_kg)
    SELECT t.data,
           tr.nome                                              AS transportadora,
           COALESCE(d.qtd_pedidos, 0)                           AS qtd_pedidos,
           round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2)  AS peso_kg
    FROM (SELECT min(dt_saida)::date AS inicio, max(dt_saida)::date AS fim FROM public.fato_entregas) p
    JOIN public.dim_tempo t ON t.data BETWEEN p.inicio AND p.fim
    CROSS JOIN public.dim_transportadora tr
    LEFT JOIN public.fato_peso_diario d
           ON d.sk_tempo = t.sk_tempo AND d.sk_transportadora = tr.sk_transportadora;
$f$;

-- quantas linhas da tabela de agora nao sao as que a carga deixaria
CREATE FUNCTION pg_temp.diferentes() RETURNS bigint LANGUAGE sql AS $f$
    SELECT count(*) FROM (
        (SELECT data, transportadora::text, qtd_pedidos::bigint, peso_kg::numeric FROM chamados.peso_dia
         EXCEPT ALL
         SELECT data, transportadora::text, qtd_pedidos::bigint, peso_kg::numeric FROM (
             SELECT t.data,
                    tr.nome                                              AS transportadora,
                    COALESCE(d.qtd_pedidos, 0)                           AS qtd_pedidos,
                    round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2)  AS peso_kg
             FROM (SELECT min(dt_saida)::date AS inicio, max(dt_saida)::date AS fim FROM public.fato_entregas) p
             JOIN public.dim_tempo t ON t.data BETWEEN p.inicio AND p.fim
             CROSS JOIN public.dim_transportadora tr
             LEFT JOIN public.fato_peso_diario d
                    ON d.sk_tempo = t.sk_tempo AND d.sk_transportadora = tr.sk_transportadora
         ) c)
        UNION ALL
        (SELECT data, transportadora::text, qtd_pedidos::bigint, peso_kg::numeric FROM (
             SELECT t.data,
                    tr.nome                                              AS transportadora,
                    COALESCE(d.qtd_pedidos, 0)                           AS qtd_pedidos,
                    round(COALESCE(d.peso_total_gramas, 0) / 1000.0, 2)  AS peso_kg
             FROM (SELECT min(dt_saida)::date AS inicio, max(dt_saida)::date AS fim FROM public.fato_entregas) p
             JOIN public.dim_tempo t ON t.data BETWEEN p.inicio AND p.fim
             CROSS JOIN public.dim_transportadora tr
             LEFT JOIN public.fato_peso_diario d
                    ON d.sk_tempo = t.sk_tempo AND d.sk_transportadora = tr.sk_transportadora
         ) c
         EXCEPT ALL
         SELECT data, transportadora::text, qtd_pedidos::bigint, peso_kg::numeric FROM chamados.peso_dia)
    ) x
$f$;

-- um cenario: mexe na origem (antes da carga) ou na tabela (depois), roda os testes
CREATE FUNCTION pg_temp.cenario(na_origem text, na_tabela text,
                                OUT barrado text, OUT erro text, OUT falhas bigint, OUT pegos text)
LANGUAGE plpgsql AS $f$
BEGIN
    BEGIN
        IF na_origem IS NOT NULL THEN EXECUTE na_origem; END IF;
        PERFORM pg_temp.recarregar();
        IF na_tabela IS NOT NULL THEN EXECUTE na_tabela; END IF;
    EXCEPTION WHEN OTHERS THEN
        barrado := SQLERRM;
        RETURN;
    END;
    BEGIN
        SELECT coalesce(sum(t.falhas), 0),
               string_agg(format('"%s"', t.teste), ', ' ORDER BY t.teste) FILTER (WHERE t.falhas > 0)
          INTO falhas, pegos
          FROM chamados.testes_peso_dia t;
    EXCEPTION WHEN OTHERS THEN
        erro := SQLERRM;
    END;
END $f$;

CREATE FUNCTION pg_temp.conferir() RETURNS TABLE(ok boolean, texto text) LANGUAGE plpgsql AS $f$
DECLARE
    c record;
    r record;
    n bigint;
BEGIN
    n := pg_temp.diferentes();
    ok := n = 0;
    texto := CASE WHEN n = 0 THEN 'a chamados.peso_dia de hoje está como a carga deixa'
                  ELSE format('a chamados.peso_dia de hoje tem %s linha(s) que a carga não deixaria: '
                              'recrie com make sql f=chamados/s3.sql', n) END;
    RETURN NEXT;
    IF NOT ok THEN RETURN; END IF;

    FOR c IN SELECT * FROM (VALUES
        (1, true, 'a tabela de hoje, certa', NULL, NULL),
        (2, false, 'um dia carregado duas vezes', NULL,
            $e$INSERT INTO chamados.peso_dia (data, transportadora, qtd_pedidos, peso_kg)
               SELECT data, transportadora, qtd_pedidos, peso_kg FROM chamados.peso_dia
               WHERE data = DATE '2026-06-10'$e$),
        (3, false, 'os dias sem caminhão sumiram', NULL,
            $e$DELETE FROM chamados.peso_dia WHERE qtd_pedidos = 0$e$),
        (4, false, 'a carga da última noite não rodou', NULL,
            $e$DELETE FROM chamados.peso_dia WHERE data = (SELECT max(data) FROM chamados.peso_dia)$e$),
        (5, false, 'o peso de um dia veio vazio', NULL,
            $e$UPDATE chamados.peso_dia SET peso_kg = NULL WHERE data = DATE '2026-07-20'$e$),
        (6, false, 'um dia com os números do dia anterior', NULL,
            $e$UPDATE chamados.peso_dia SET qtd_pedidos = 11, peso_kg = 551.60
               WHERE data = DATE '2026-08-24' AND transportadora = 'Sudeste Log'$e$),
        (7, true, 'a tabela de três noites atrás (a origem até 29/08), certa',
            $e$DELETE FROM public.fato_peso_diario d USING public.dim_tempo t
               WHERE t.sk_tempo = d.sk_tempo AND t.data > DATE '2026-08-29';
               DELETE FROM public.fato_entregas      WHERE dt_saida  >= DATE '2026-08-30';
               DELETE FROM public.fato_ciclo_pedido  WHERE dt_criado >= DATE '2026-08-30';
               DELETE FROM public.fato_pedidos       WHERE dt_venda  >= DATE '2026-08-30'$e$, NULL),
        (8, false, 'o incidente de novo, em outra transportadora (a origem errou junto)',
            $e$UPDATE public.fato_peso_diario SET peso_total_gramas = peso_total_gramas * 1000
               WHERE sk_transportadora = 1
                 AND sk_tempo IN (SELECT sk_tempo FROM public.dim_tempo
                                  WHERE data BETWEEN DATE '2026-08-12' AND DATE '2026-08-14')$e$, NULL)
    ) v(i, certa, nome, na_origem, na_tabela) ORDER BY v.i
    LOOP
        SELECT * INTO r FROM pg_temp.cenario(c.na_origem, c.na_tabela);
        IF r.erro IS NOT NULL THEN
            ok := false;
            texto := format('%s: os seus testes deram erro: %s', c.nome, r.erro);
        ELSIF c.certa AND r.barrado IS NOT NULL THEN
            ok := false;
            texto := format('%s: a carga foi recusada pela tabela, e os dados estavam certos (%s)', c.nome, r.barrado);
        ELSIF c.certa AND r.falhas > 0 THEN
            ok := false;
            texto := format('%s: alarme falso, os dados estão certos e %s acusou(aram) %s falha(s)', c.nome, r.pegos, r.falhas);
        ELSIF c.certa THEN
            ok := true;
            texto := format('%s: nenhum teste acusou nada', c.nome);
        ELSIF r.barrado IS NOT NULL THEN
            ok := true;
            texto := format('%s: a própria tabela recusou', c.nome);
        ELSIF r.falhas > 0 THEN
            ok := true;
            texto := format('%s: pego por %s', c.nome, r.pegos);
        ELSE
            ok := false;
            texto := format('%s: nenhum teste acusou', c.nome);
        END IF;
        RETURN NEXT;
    END LOOP;
END $f$;

SELECT * FROM pg_temp.conferir();
