-- objeto: chamados.cliente_dia
-- A conferencia roda a SUA carga como o agendador faria, dentro de uma transacao que
-- nunca e confirmada: no fim, a chamados.cliente_dia volta a ser o que era.
--   1. a tabela vazia, carga ate 20/08 (do zero)
--   2. a noite de 21/08 (so o dia novo)
--   3. a noite de 21/08 de novo (o agendador repetiu)
--   4. a noite de 01/09, depois de 11 noites sem rodar
-- Em cada passo, a tabela tem que ser igual ao calculo completo (o da carga original),
-- e nenhuma linha de um dia anterior ao ultimo ja carregado pode ser regravada. Na noite
-- de 21/08, a carga tambem nao pode ler do DW mais que metade do que leu a carga do zero
-- (linhas lidas, pelo pg_stat_xact_user_tables): se le, ainda recalcula o historico.
BEGIN;

-- o calculo completo, do jeito original, ate 01/09
CREATE TEMP TABLE _ref AS
WITH pedidos AS (
    SELECT p.id AS id_pessoa, c.dt_criado, c.valor_total
    FROM public.fato_ciclo_pedido c
    JOIN public.dim_pessoas p ON p.sk_pessoa = c.sk_pessoa
),
clientes AS (
    SELECT id AS id_pessoa, min(created_at)::date AS dt_cadastro
    FROM public.dim_pessoas
    GROUP BY id
),
grade AS (
    SELECT c.id_pessoa, c.dt_cadastro, t.data
    FROM clientes c
    JOIN public.dim_tempo t
      ON t.data BETWEEN GREATEST(c.dt_cadastro, DATE '2026-03-05') AND DATE '2026-09-01'
),
pedidos_dia AS (
    SELECT id_pessoa, dt_criado::date AS data, count(*) AS qtd, sum(valor_total) AS valor
    FROM pedidos
    GROUP BY 1, 2
),
diario AS (
    SELECT g.id_pessoa, g.dt_cadastro, g.data,
           COALESCE(pd.qtd, 0)   AS qtd,
           COALESCE(pd.valor, 0) AS valor
    FROM grade g
    LEFT JOIN pedidos_dia pd ON pd.id_pessoa = g.id_pessoa AND pd.data = g.data
)
SELECT d.id_pessoa,
       d.data,
       d.data - d.dt_cadastro                                              AS dias_de_cadastro,
       COALESCE(sum(d.qtd) OVER ate_ontem, 0)                              AS qtd_pedidos_total,
       COALESCE(sum(d.qtd) OVER ultimos_30, 0)                             AS qtd_pedidos_30d,
       round(sum(d.valor) OVER ate_ontem / NULLIF(sum(d.qtd) OVER ate_ontem, 0), 2) AS valor_medio_pedido,
       d.data - max(CASE WHEN d.qtd > 0 THEN d.data END) OVER ate_ontem    AS dias_desde_ultimo_pedido
FROM diario d
WINDOW ate_ontem  AS (PARTITION BY d.id_pessoa ORDER BY d.data
                      ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING),
       ultimos_30 AS (PARTITION BY d.id_pessoa ORDER BY d.data
                      ROWS BETWEEN 30 PRECEDING AND 1 PRECEDING);

-- roda a carga do aluno; devolve o erro, se houver
CREATE FUNCTION pg_temp.carga(dia date) RETURNS text LANGUAGE plpgsql AS $f$
BEGIN
    CALL chamados.carga_noturna(dia);
    RETURN NULL;
EXCEPTION WHEN OTHERS THEN
    RETURN SQLERRM;
END $f$;

-- quantas linhas do DW (schema public) esta transacao ja leu
CREATE FUNCTION pg_temp.lidas() RETURNS bigint LANGUAGE sql AS $f$
    SELECT coalesce(sum(seq_tup_read + coalesce(idx_tup_fetch, 0)), 0)::bigint
    FROM pg_stat_xact_user_tables
    WHERE schemaname = 'public'
$f$;

-- quantas linhas nao batem com o calculo completo ate o dia, e um exemplo
CREATE FUNCTION pg_temp.diferencas(ate date, OUT n bigint, OUT exemplo text) LANGUAGE sql AS $f$
    SELECT count(*),
           (array_agg(format('cliente %s, dia %s: %s', id_pessoa, to_char(data, 'DD/MM'), tipo)
                      ORDER BY data, id_pessoa))[1]
    FROM (
        SELECT coalesce(a.id_pessoa, r.id_pessoa) AS id_pessoa, coalesce(a.data, r.data) AS data,
               CASE WHEN a.id_pessoa IS NULL THEN 'a linha falta'
                    WHEN r.id_pessoa IS NULL THEN 'a linha não devia existir'
                    ELSE 'os números são outros' END AS tipo
        FROM chamados.cliente_dia a
        FULL JOIN (SELECT * FROM _ref WHERE data <= ate) r
               ON r.id_pessoa = a.id_pessoa AND r.data = a.data
        WHERE a.id_pessoa IS NULL OR r.id_pessoa IS NULL
           OR (a.dias_de_cadastro, a.qtd_pedidos_total, a.qtd_pedidos_30d,
               a.valor_medio_pedido, a.dias_desde_ultimo_pedido)
              IS DISTINCT FROM
              (r.dias_de_cadastro, r.qtd_pedidos_total, r.qtd_pedidos_30d,
               r.valor_medio_pedido, r.dias_desde_ultimo_pedido)
        UNION ALL
        SELECT id_pessoa, data, 'a linha está repetida'
        FROM chamados.cliente_dia
        GROUP BY id_pessoa, data
        HAVING count(*) > 1
    ) x
$f$;

-- uma noite do agendador: guarda a versao de cada linha antiga, roda e compara
CREATE FUNCTION pg_temp.noite(dia date, rotulo text, sucesso text, cheia bigint,
                              OUT ok boolean, OUT texto text)
LANGUAGE plpgsql AS $f$
DECLARE
    erro text;
    ultimo date;
    d record;
    regravadas bigint;
    antes bigint;
    lidas bigint;
BEGIN
    SELECT max(data) INTO ultimo FROM chamados.cliente_dia;
    CREATE TEMP TABLE IF NOT EXISTS _foto (linha tid, versao text, id_pessoa bigint, data date);
    TRUNCATE _foto;
    INSERT INTO _foto
        SELECT ctid, xmin::text, id_pessoa, data FROM chamados.cliente_dia WHERE data < ultimo;
    antes := pg_temp.lidas();
    erro := pg_temp.carga(dia);
    lidas := pg_temp.lidas() - antes;
    IF erro IS NOT NULL THEN
        ok := false;
        texto := format('%s: a carga deu erro: %s', rotulo, erro);
        RETURN;
    END IF;
    SELECT count(*) INTO regravadas
    FROM _foto f
    WHERE NOT EXISTS (SELECT 1 FROM chamados.cliente_dia a
                      WHERE a.ctid = f.linha AND a.xmin::text = f.versao
                        AND a.id_pessoa = f.id_pessoa AND a.data = f.data);
    SELECT * INTO d FROM pg_temp.diferencas(dia);
    IF d.n > 0 THEN
        ok := false;
        texto := format('%s: %s linha(s) não batem com o cálculo completo (ex.: %s)', rotulo, d.n, d.exemplo);
    ELSIF regravadas > 0 THEN
        ok := false;
        texto := format('%s: o resultado bate, mas a carga regravou %s linha(s) de dias que já estavam '
                        'carregados (até %s). Cada noite só pode calcular o que é novo',
                        rotulo, regravadas, to_char(ultimo - 1, 'DD/MM'));
    ELSIF cheia IS NOT NULL AND lidas > cheia / 2 THEN
        ok := false;
        texto := format('%s: a noite leu quase tanto quanto a carga inteira: ela ainda recalcula o '
                        'histórico (%s linhas lidas do DW, contra %s na carga do zero)',
                        rotulo, lidas, cheia);
    ELSE
        ok := true;
        texto := sucesso;
    END IF;
END $f$;

CREATE FUNCTION pg_temp.conferir() RETURNS TABLE(ok boolean, texto text) LANGUAGE plpgsql AS $f$
DECLARE
    erro text;
    d record;
    n record;
    r record;
    antes bigint;
    cheia bigint;
BEGIN
    -- 1. do zero
    DELETE FROM chamados.cliente_dia;
    antes := pg_temp.lidas();
    erro := pg_temp.carga(DATE '2026-08-20');
    cheia := pg_temp.lidas() - antes;
    IF erro IS NOT NULL THEN
        ok := false;
        texto := format('carga do zero (tabela vazia, até 20/08): deu erro: %s', erro);
        RETURN NEXT;
        RETURN;
    END IF;
    SELECT * INTO d FROM pg_temp.diferencas(DATE '2026-08-20');
    ok := d.n = 0;
    texto := CASE WHEN d.n = 0
                  THEN 'do zero: com a tabela vazia, a carga até 20/08 traz tudo, igual ao cálculo completo'
                  ELSE format('carga do zero (tabela vazia, até 20/08): %s linha(s) não batem com o cálculo completo (ex.: %s)', d.n, d.exemplo)
             END;
    RETURN NEXT;
    IF NOT ok THEN RETURN; END IF;

    -- 2 a 4. as noites
    FOR n IN SELECT * FROM (VALUES
            (1, DATE '2026-08-21', 'na noite de 21/08',
                'a noite de 21/08: só o dia novo foi calculado e gravado, igual ao cálculo completo', true),
            (2, DATE '2026-08-21', 'quando a noite de 21/08 rodou de novo',
                'a noite de 21/08 de novo (o agendador repetiu): nada duplicou, nada foi regravado', false),
            (3, DATE '2026-09-01', 'na noite de 01/09, depois de 11 noites sem rodar',
                'a noite de 01/09, depois de 11 noites sem rodar: entraram todos os dias que faltavam', false)
        ) v(i, dia, rotulo, sucesso, mede) ORDER BY v.i
    LOOP
        SELECT * INTO r FROM pg_temp.noite(n.dia, n.rotulo, n.sucesso, CASE WHEN n.mede THEN cheia END);
        ok := r.ok;
        texto := r.texto;
        RETURN NEXT;
        EXIT WHEN NOT r.ok;
    END LOOP;
END $f$;

SELECT * FROM pg_temp.conferir();
