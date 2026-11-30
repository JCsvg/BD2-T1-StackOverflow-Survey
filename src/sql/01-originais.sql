-- 01-originais.sql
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

-- 2023: 84 colunas
DROP TABLE IF EXISTS original.survey_2023 CASCADE;
CREATE TABLE original.survey_2023 (
    "responseid" text PRIMARY KEY,
    "q120" text,
    "mainbranch" text,
    "age" text,
    "employment" text,
    "remotework" text,
    "codingactivities" text,
    "edlevel" text,
    "learncode" text,
    "learncodeonline" text,
    "learncodecoursescert" text,
    "yearscode" text,
    "yearscodepro" text,
    "devtype" text,
    "orgsize" text,
    "purchaseinfluence" text,
    "techlist" text,
    "buynewtool" text,
    "country" text,
    "currency" text,
    "comptotal" text,
    "languagehaveworkedwith" text,
    "languagewanttoworkwith" text,
    "databasehaveworkedwith" text,
    "databasewanttoworkwith" text,
    "platformhaveworkedwith" text,
    "platformwanttoworkwith" text,
    "webframehaveworkedwith" text,
    "webframewanttoworkwith" text,
    "misctechhaveworkedwith" text,
    "misctechwanttoworkwith" text,
    "toolstechhaveworkedwith" text,
    "toolstechwanttoworkwith" text,
    "newcollabtoolshaveworkedwith" text,
    "newcollabtoolswanttoworkwith" text,
    "opsyspersonal_use" text,  -- OpSysPersonal use
    "opsysprofessional_use" text,  -- OpSysProfessional use
    "officestackasynchaveworkedwith" text,
    "officestackasyncwanttoworkwith" text,
    "officestacksynchaveworkedwith" text,
    "officestacksyncwanttoworkwith" text,
    "aisearchhaveworkedwith" text,
    "aisearchwanttoworkwith" text,
    "aidevhaveworkedwith" text,
    "aidevwanttoworkwith" text,
    "newsosites" text,
    "sovisitfreq" text,
    "soaccount" text,
    "sopartfreq" text,
    "socomm" text,
    "soai" text,
    "aiselect" text,
    "aisent" text,
    "aiacc" text,
    "aiben" text,
    "aitoolinterested_in_using" text,  -- AIToolInterested in Using
    "aitoolcurrently_using" text,  -- AIToolCurrently Using
    "aitoolnot_interested_in_using" text,  -- AIToolNot interested in Using
    "ainextvery_different" text,  -- AINextVery different
    "ainextneither_different_nor_similar" text,  -- AINextNeither different nor similar
    "ainextsomewhat_similar" text,  -- AINextSomewhat similar
    "ainextvery_similar" text,  -- AINextVery similar
    "ainextsomewhat_different" text,  -- AINextSomewhat different
    "tbranch" text,
    "icorpm" text,
    "workexp" text,
    "knowledge_1" text,
    "knowledge_2" text,
    "knowledge_3" text,
    "knowledge_4" text,
    "knowledge_5" text,
    "knowledge_6" text,
    "knowledge_7" text,
    "knowledge_8" text,
    "frequency_1" text,
    "frequency_2" text,
    "frequency_3" text,
    "timesearching" text,
    "timeanswering" text,
    "professionaltech" text,
    "industry" text,
    "surveylength" text,
    "surveyease" text,
    "convertedcompyearly" text
);

-- 2024: 114 colunas
DROP TABLE IF EXISTS original.survey_2024 CASCADE;
CREATE TABLE original.survey_2024 (
    "responseid" text PRIMARY KEY,
    "mainbranch" text,
    "age" text,
    "employment" text,
    "remotework" text,
    "check" text,
    "codingactivities" text,
    "edlevel" text,
    "learncode" text,
    "learncodeonline" text,
    "techdoc" text,
    "yearscode" text,
    "yearscodepro" text,
    "devtype" text,
    "orgsize" text,
    "purchaseinfluence" text,
    "buynewtool" text,
    "buildvsbuy" text,
    "techendorse" text,
    "country" text,
    "currency" text,
    "comptotal" text,
    "languagehaveworkedwith" text,
    "languagewanttoworkwith" text,
    "languageadmired" text,
    "databasehaveworkedwith" text,
    "databasewanttoworkwith" text,
    "databaseadmired" text,
    "platformhaveworkedwith" text,
    "platformwanttoworkwith" text,
    "platformadmired" text,
    "webframehaveworkedwith" text,
    "webframewanttoworkwith" text,
    "webframeadmired" text,
    "embeddedhaveworkedwith" text,
    "embeddedwanttoworkwith" text,
    "embeddedadmired" text,
    "misctechhaveworkedwith" text,
    "misctechwanttoworkwith" text,
    "misctechadmired" text,
    "toolstechhaveworkedwith" text,
    "toolstechwanttoworkwith" text,
    "toolstechadmired" text,
    "newcollabtoolshaveworkedwith" text,
    "newcollabtoolswanttoworkwith" text,
    "newcollabtoolsadmired" text,
    "opsyspersonal_use" text,  -- OpSysPersonal use
    "opsysprofessional_use" text,  -- OpSysProfessional use
    "officestackasynchaveworkedwith" text,
    "officestackasyncwanttoworkwith" text,
    "officestackasyncadmired" text,
    "officestacksynchaveworkedwith" text,
    "officestacksyncwanttoworkwith" text,
    "officestacksyncadmired" text,
    "aisearchdevhaveworkedwith" text,
    "aisearchdevwanttoworkwith" text,
    "aisearchdevadmired" text,
    "newsosites" text,
    "sovisitfreq" text,
    "soaccount" text,
    "sopartfreq" text,
    "sohow" text,
    "socomm" text,
    "aiselect" text,
    "aisent" text,
    "aiben" text,
    "aiacc" text,
    "aicomplex" text,
    "aitoolcurrently_using" text,  -- AIToolCurrently Using
    "aitoolinterested_in_using" text,  -- AIToolInterested in Using
    "aitoolnot_interested_in_using" text,  -- AIToolNot interested in Using
    "ainextmuch_more_integrated" text,  -- AINextMuch more integrated
    "ainextno_change" text,  -- AINextNo change
    "ainextmore_integrated" text,  -- AINextMore integrated
    "ainextless_integrated" text,  -- AINextLess integrated
    "ainextmuch_less_integrated" text,  -- AINextMuch less integrated
    "aithreat" text,
    "aiethics" text,
    "aichallenges" text,
    "tbranch" text,
    "icorpm" text,
    "workexp" text,
    "knowledge_1" text,
    "knowledge_2" text,
    "knowledge_3" text,
    "knowledge_4" text,
    "knowledge_5" text,
    "knowledge_6" text,
    "knowledge_7" text,
    "knowledge_8" text,
    "knowledge_9" text,
    "frequency_1" text,
    "frequency_2" text,
    "frequency_3" text,
    "timesearching" text,
    "timeanswering" text,
    "frustration" text,
    "professionaltech" text,
    "professionalcloud" text,
    "professionalquestion" text,
    "industry" text,
    "jobsatpoints_1" text,
    "jobsatpoints_4" text,
    "jobsatpoints_5" text,
    "jobsatpoints_6" text,
    "jobsatpoints_7" text,
    "jobsatpoints_8" text,
    "jobsatpoints_9" text,
    "jobsatpoints_10" text,
    "jobsatpoints_11" text,
    "surveylength" text,
    "surveyease" text,
    "convertedcompyearly" text,
    "jobsat" text
);

-- 2025: 172 colunas
DROP TABLE IF EXISTS original.survey_2025 CASCADE;
CREATE TABLE original.survey_2025 (
    "responseid" text PRIMARY KEY,
    "mainbranch" text,
    "age" text,
    "edlevel" text,
    "employment" text,
    "employmentaddl" text,
    "workexp" text,
    "learncodechoose" text,
    "learncode" text,
    "learncodeai" text,
    "ailearnhow" text,
    "yearscode" text,
    "devtype" text,
    "orgsize" text,
    "icorpm" text,
    "remotework" text,
    "purchaseinfluence" text,
    "techendorseintro" text,
    "techendorse_1" text,
    "techendorse_2" text,
    "techendorse_3" text,
    "techendorse_4" text,
    "techendorse_5" text,
    "techendorse_6" text,
    "techendorse_7" text,
    "techendorse_8" text,
    "techendorse_9" text,
    "techendorse_13" text,
    "techendorse_13_text" text,
    "techoppose_1" text,
    "techoppose_2" text,
    "techoppose_3" text,
    "techoppose_5" text,
    "techoppose_7" text,
    "techoppose_9" text,
    "techoppose_11" text,
    "techoppose_13" text,
    "techoppose_16" text,
    "techoppose_15" text,
    "techoppose_15_text" text,
    "industry" text,
    "jobsatpoints_1" text,
    "jobsatpoints_2" text,
    "jobsatpoints_3" text,
    "jobsatpoints_4" text,
    "jobsatpoints_5" text,
    "jobsatpoints_6" text,
    "jobsatpoints_7" text,
    "jobsatpoints_8" text,
    "jobsatpoints_9" text,
    "jobsatpoints_10" text,
    "jobsatpoints_11" text,
    "jobsatpoints_13" text,
    "jobsatpoints_14" text,
    "jobsatpoints_15" text,
    "jobsatpoints_16" text,
    "jobsatpoints_15_text" text,
    "aithreat" text,
    "newrole" text,
    "toolcountwork" text,
    "toolcountpersonal" text,
    "country" text,
    "currency" text,
    "comptotal" text,
    "languagechoice" text,
    "languagehaveworkedwith" text,
    "languagewanttoworkwith" text,
    "languageadmired" text,
    "languageshaveentry" text,
    "languageswantentry" text,
    "databasechoice" text,
    "databasehaveworkedwith" text,
    "databasewanttoworkwith" text,
    "databaseadmired" text,
    "databasehaveentry" text,
    "databasewantentry" text,
    "platformchoice" text,
    "platformhaveworkedwith" text,
    "platformwanttoworkwith" text,
    "platformadmired" text,
    "platformhaveentry" text,
    "platformwantentry" text,
    "webframechoice" text,
    "webframehaveworkedwith" text,
    "webframewanttoworkwith" text,
    "webframeadmired" text,
    "webframehaveentry" text,
    "webframewantentry" text,
    "devenvschoice" text,
    "devenvshaveworkedwith" text,
    "devenvswanttoworkwith" text,
    "devenvsadmired" text,
    "devenvhaveentry" text,
    "devenvwantentry" text,
    "sotagshaveworkedwith" text,
    "sotagswanttoworkwith" text,
    "sotagsadmired" text,
    "sotagshaveentry" text,
    "sotagswant_entry" text,  -- SOTagsWant Entry
    "opsyspersonal_use" text,  -- OpSysPersonal use
    "opsysprofessional_use" text,  -- OpSysProfessional use
    "officestackasynchaveworkedwith" text,
    "officestackasyncwanttoworkwith" text,
    "officestackasyncadmired" text,
    "officestackhaveentry" text,
    "officestackwantentry" text,
    "commplatformhaveworkedwith" text,
    "commplatformwanttoworkwith" text,
    "commplatformadmired" text,
    "commplatformhaveentr" text,
    "commplatformwantentr" text,
    "aimodelschoice" text,
    "aimodelshaveworkedwith" text,
    "aimodelswanttoworkwith" text,
    "aimodelsadmired" text,
    "aimodelshaveentry" text,
    "aimodelswantentry" text,
    "soaccount" text,
    "sovisitfreq" text,
    "soduration" text,
    "sopartfreq" text,
    "so_dev_content" text,
    "so_actions_1" text,
    "so_actions_16" text,
    "so_actions_3" text,
    "so_actions_4" text,
    "so_actions_5" text,
    "so_actions_6" text,
    "so_actions_9" text,
    "so_actions_7" text,
    "so_actions_10" text,
    "so_actions_15" text,
    "so_actions_15_text" text,
    "socomm" text,
    "sofriction" text,
    "aiselect" text,
    "aisent" text,
    "aiacc" text,
    "aicomplex" text,
    "aitoolcurrently_partially_ai" text,  -- AIToolCurrently partially AI
    "aitooldon_t_plan_to_use_ai_for_this_task" text,  -- AIToolDon't plan to use AI for this task
    "aitoolplan_to_partially_use_ai" text,  -- AIToolPlan to partially use AI
    "aitoolplan_to_mostly_use_ai" text,  -- AIToolPlan to mostly use AI
    "aitoolcurrently_mostly_ai" text,  -- AIToolCurrently mostly AI
    "aifrustration" text,
    "aiexplain" text,
    "aiagents" text,
    "aiagentchange" text,
    "aiagent_uses" text,
    "agentusesgeneral" text,
    "aiagentimpactsomewhat_agree" text,  -- AIAgentImpactSomewhat agree
    "aiagentimpactneutral" text,
    "aiagentimpactsomewhat_disagree" text,  -- AIAgentImpactSomewhat disagree
    "aiagentimpactstrongly_agree" text,  -- AIAgentImpactStrongly agree
    "aiagentimpactstrongly_disagree" text,  -- AIAgentImpactStrongly disagree
    "aiagentchallengesneutral" text,
    "aiagentchallengessomewhat_disagree" text,  -- AIAgentChallengesSomewhat disagree
    "aiagentchallengesstrongly_agree" text,  -- AIAgentChallengesStrongly agree
    "aiagentchallengessomewhat_agree" text,  -- AIAgentChallengesSomewhat agree
    "aiagentchallengesstrongly_disagree" text,  -- AIAgentChallengesStrongly disagree
    "aiagentknowledge" text,
    "aiagentknowwrite" text,
    "aiagentorchestration" text,
    "aiagentorchwrite" text,
    "aiagentobservesecure" text,
    "aiagentobswrite" text,
    "aiagentexternal" text,
    "aiagentextwrite" text,
    "aihuman" text,
    "aiopen" text,
    "convertedcompyearly" text,
    "jobsat" text
);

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
    FOREACH v_ano IN ARRAY ARRAY[2023, 2024, 2025] LOOP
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
