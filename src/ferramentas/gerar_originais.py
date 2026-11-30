"""Gera src/sql/01-originais.sql a partir do cabeçalho dos CSVs em src/data/.

Uso (da raiz do projeto): mise run gerar:originais

O arquivo gerado tem:
  1. CREATE SCHEMA original e CREATE TABLE original.survey_AAAA, uma por ano,
     uma coluna text por coluna do CSV (item 1)
  2. original.carga_original(ano, '90' | '10', arquivo)  carrega os 90% ou os 10% finais
     (itens 1 e 5). O caminho do CSV é PARÂMETRO: o arquivo gerado não depende de nenhuma
     pasta deste projeto, porque o professor só recebe o entrega.sql
  3. original.verificar_originais()  mostra as contagens com RAISE NOTICE

Como o CSV é dividido: a carga '90' copia o CSV inteiro para original.stg_AAAA (tabela de
apoio igual à original) e passa para survey_AAAA só os primeiros 90%, na ordem do arquivo
(ordem física das linhas, ORDER BY ctid). A carga '10' passa o resto e apaga a stg_AAAA.
A lista de colunas só aparece uma vez por ano, no CREATE TABLE.
"""
import csv
import re
import sys
from pathlib import Path

ANOS = (2023, 2024, 2025)
RAIZ = Path(__file__).resolve().parents[2]
DADOS = RAIZ / "src" / "data"
SAIDA = RAIZ / "src" / "sql" / "01-originais.sql"

csv.field_size_limit(10**9)


def nome_sql(coluna):
    """OpSysPersonal use -> opsyspersonal_use. Só letras minúsculas, números e _."""
    n = re.sub(r"[^a-z0-9]+", "_", coluna.lower()).strip("_")
    return "c_" + n if n[0].isdigit() else n


def q(nome):
    """Entre aspas, porque nomes como check são palavras reservadas do SQL."""
    return f'"{nome}"'


def colunas(ano):
    with open(DADOS / f"survey_{ano}.csv", newline="", encoding="utf-8-sig") as f:
        originais = next(csv.reader(f))
    sql = [nome_sql(c) for c in originais]
    if len(set(sql)) != len(sql):
        sys.exit(f"{ano}: dois nomes viram o mesmo depois de normalizar")
    if max(len(c) for c in sql) > 63:
        sys.exit(f"{ano}: nome maior que 63 caracteres (limite do PostgreSQL)")
    if sql[0] != "responseid":
        sys.exit(f"{ano}: a primeira coluna deveria ser ResponseId")
    return originais, sql


def tabela(ano, originais, sql):
    linhas = []
    for i, (o, c) in enumerate(zip(originais, sql)):
        virgula = "," if i < len(sql) - 1 else ""
        pk = " PRIMARY KEY" if i == 0 else ""
        # comenta o nome original só quando mudou além de maiúscula/minúscula
        nota = f"  -- {o}" if o.lower() != c else ""
        linhas.append(f"    {q(c)} text{pk}{virgula}{nota}")
    corpo = "\n".join(linhas)
    return f"""-- {ano}: {len(sql)} colunas
DROP TABLE IF EXISTS original.survey_{ano} CASCADE;
CREATE TABLE original.survey_{ano} (
{corpo}
);
"""


CABECALHO = """-- 01-originais.sql
--
-- Item 1: uma tabela por ano com o esquema do survey. Todas as colunas são text:
-- a conversão de tipos fica para o item 3. Nomes de coluna em minúsculas, com _ no
-- lugar de espaço e símbolos (o nome original aparece em comentário quando muda).
--
-- COMO CARREGAR OS CSVs (este script não depende de nenhuma pasta do computador do autor):
-- as funções abaixo RECEBEM o caminho do arquivo. Exemplo, para o ano de 2023:
--   SELECT original.carga_original(2023, '90', '/caminho/no/servidor/survey_2023.csv');
--   SELECT original.carga_original(2023, '10');   -- os 10% finais (item 5), sem arquivo
-- O COPY roda NO SERVIDOR do banco: o caminho precisa existir na máquina do servidor e o
-- usuário precisa de permissão de leitura nele (superusuário ou o papel pg_read_server_files).
--
-- Funções deste arquivo:
--   original.carga_original(p_ano, p_parte, p_arquivo)   carrega os 90% (item 1) ou os 10% (item 5)
--   original.verificar_originais()                       mostra as contagens

CREATE SCHEMA IF NOT EXISTS original;

"""

FUNCAO_CARGA = """
-- ==================================================================
--                        1. carga_original
-- ==================================================================
-- descrição: carrega o CSV de UM ano na tabela original: os 90% primeiros (item 1) ou os 10%
--            finais (item 5, depois dos triggers). Divide por registro, não por linha do arquivo.
-- entrada: p_ano 2023, 2024 ou 2025; p_parte '90' ou '10';
--          p_arquivo caminho do CSV no servidor do banco (obrigatório só na parte '90').
-- saida: void (mostra as contagens com RAISE NOTICE).
CREATE OR REPLACE FUNCTION original.carga_original(
    p_ano     integer,
    p_parte   text,
    p_arquivo text DEFAULT NULL
)
RETURNS void
AS $$
DECLARE
    v_survey text := format('original.survey_%s', p_ano);
    v_stg    text := format('original.stg_%s', p_ano);
    v_total  bigint;  -- registros do CSV
    v_corte  bigint;  -- até que registro vão os 90%
    v_n      bigint;  -- linhas inseridas agora
BEGIN
    IF p_parte NOT IN ('90', '10') THEN
        RAISE EXCEPTION 'parte deve ser ''90'' ou ''10'', recebi %', p_parte;
    END IF;

    IF to_regclass(v_survey) IS NULL THEN
        RAISE EXCEPTION 'não existe a tabela % (ano deve ser 2023, 2024 ou 2025)', v_survey;
    END IF;

    IF p_parte = '90' THEN
        IF p_arquivo IS NULL THEN
            RAISE EXCEPTION 'informe o caminho do CSV de % em p_arquivo', p_ano;
        END IF;

        -- tabela de apoio: igual à original, guarda o CSV inteiro até os 10% serem carregados
        EXECUTE format('CREATE TABLE IF NOT EXISTS %s (LIKE %s)', v_stg, v_survey);
        EXECUTE format('TRUNCATE %s, %s', v_survey, v_stg);
        EXECUTE format('COPY %s FROM %L WITH (FORMAT csv, HEADER true)', v_stg, p_arquivo);

        EXECUTE format('SELECT count(*) FROM %s', v_stg) INTO v_total;
        v_corte := floor(v_total * 0.9);

        EXECUTE format('INSERT INTO %s SELECT * FROM %s ORDER BY ctid LIMIT %s',
                       v_survey, v_stg, v_corte);
        GET DIAGNOSTICS v_n = ROW_COUNT;
        RAISE NOTICE '%: % linhas no CSV, % carregadas (90%%)', p_ano, v_total, v_n;
    ELSE
        IF to_regclass(v_stg) IS NULL THEN
            RAISE EXCEPTION '% não existe: rode original.carga_original(%, ''90'', arquivo) antes',
                            v_stg, p_ano;
        END IF;

        EXECUTE format('SELECT count(*) FROM %s', v_stg) INTO v_total;
        v_corte := floor(v_total * 0.9);

        EXECUTE format('INSERT INTO %s SELECT * FROM %s ORDER BY ctid OFFSET %s',
                       v_survey, v_stg, v_corte);
        GET DIAGNOSTICS v_n = ROW_COUNT;
        RAISE NOTICE '%: % linhas carregadas (10%% finais)', p_ano, v_n;

        EXECUTE format('DROP TABLE %s', v_stg);
    END IF;

END;
$$
LANGUAGE plpgsql;
"""

FUNCAO_VERIFICAR = """
-- ==================================================================
--                      2. verificar_originais
-- ==================================================================
-- descrição: mostra, por ano, quantas linhas há na tabela original e quantas ainda faltam
--            carregar. Serve para conferir a carga dos 90% e dos 10%.
-- entrada: nenhuma.
-- saida: void (mostra as contagens com RAISE NOTICE).
CREATE OR REPLACE FUNCTION original.verificar_originais()
RETURNS void
AS $$
DECLARE
    v_ano      integer;
    v_n_origin bigint;
    v_n_apoio  bigint;
BEGIN
    FOREACH v_ano IN ARRAY ARRAY[{anos}] LOOP
        EXECUTE format('SELECT count(*) FROM original.survey_%s', v_ano) INTO v_n_origin;
        IF to_regclass('original.stg_' || v_ano) IS NULL THEN
            RAISE NOTICE '%: % linhas na tabela original (tabela de apoio já removida)', v_ano, v_n_origin;
        ELSE
            EXECUTE format('SELECT count(*) FROM original.stg_%s', v_ano) INTO v_n_apoio;
            RAISE NOTICE '%: % linhas na tabela original, % no CSV, % pendentes',
                v_ano, v_n_origin, v_n_apoio, v_n_apoio - v_n_origin;
        END IF;
    END LOOP;
END;
$$
LANGUAGE plpgsql;
"""


def main():
    por_ano = {a: colunas(a) for a in ANOS}
    saida = CABECALHO
    saida += "\n".join(tabela(a, *por_ano[a]) for a in ANOS)
    saida += FUNCAO_CARGA
    saida += FUNCAO_VERIFICAR.replace("{anos}", ", ".join(str(a) for a in ANOS))
    SAIDA.write_text(saida, encoding="utf-8")
    print(f"gerado: {SAIDA.relative_to(RAIZ)}")


if __name__ == "__main__":
    main()
