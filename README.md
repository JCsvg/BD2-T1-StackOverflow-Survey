# BD2-T1: Integração dos surveys do Stack Overflow

Trabalho 1 de Banco de Dados 2 (UEL). Carrega os surveys anuais de desenvolvedores do Stack Overflow de 3 anos (2023, 2024 e 2025) em um PostgreSQL, integra os esquemas diferentes em um esquema normalizado e mantém essa integração atualizada com funções e triggers em PL/pgSQL.

A especificação completa está em [docs/expecificacoes.md](docs/expecificacoes.md).

## O que o trabalho faz

| Item | O que | Arquivo |
|---|---|---|
| 1 | Uma tabela por ano com o esquema original, carregando os primeiros 90% das linhas (`original.carga_original(ano, '90', arquivo)`) | `src/sql/01-originais.sql` |
| 2 | Esquema integrado e normalizado: 7 tabelas (ver `docs/modelagem.pdf`) | `src/sql/02-integracao.sql` |
| 3 | Funções PL/pgSQL que copiam e padronizam os dados para o esquema integrado | `src/sql/03-funcoes_carga.sql` |
| 4 | Triggers nas tabelas originais que atualizam a tabela integrada | `src/sql/04-triggers.sql` |
| 5 | Carga dos 10% restantes, para verificar que os triggers funcionam (`original.carga_original(ano, '10')`) | `src/sql/05-carga_10ct.sql` |
| 6 | Pelo menos 2 consultas analíticas sobre os dados integrados | `src/sql/06-consultas.sql` |

A entrega é um único arquivo, `src/entrega.sql`, gerado a partir dos 6 arquivos acima.

**Status:** concluído.

## Requisitos

- Docker com Docker Compose
- [mise](https://mise.jdx.dev)
- `psql` (cliente do PostgreSQL)

## Como rodar

```
cp mise.local.toml.example mise.local.toml   # e troque a senha dentro dele
mise trust                  # só na primeira vez, autoriza o mise.toml
mise run db:up              # sobe o PostgreSQL 18 e espera ficar pronto
mise run psql               # abre o console do banco
```

A conexão fica no `[env]` do [mise.toml](mise.toml) (host, porta, usuário e banco) e no `mise.local.toml` (a senha, fora do git), e o [compose.yaml](compose.yaml) usa as mesmas variáveis. O `psql` aberto pelo `mise` já enxerga os dois schemas (`PGOPTIONS`), então no console dá para escrever `SELECT * FROM resposta`.

### Tarefas do mise

| Comando | O que faz |
|---|---|
| `mise run db:up` | Sobe o banco e espera o healthcheck |
| `mise run db:down` | Para o banco, mantendo os dados |
| `mise run db:zerar` | Apaga o banco inteiro e sobe vazio (pede confirmação) |
| `mise run psql` | Abre o console já conectado |
| `mise run sql <arquivo>` | Executa um arquivo `.sql`, parando no primeiro erro |
| `mise run tudo` | Executa `src/sql/*.sql` em ordem, no banco atual |
| `mise run gerar:originais` | Gera `src/sql/01-originais.sql` a partir do cabeçalho dos CSVs |
| `mise run carga:90` | Carrega os 90% dos 3 CSVs de `src/data` (só para desenvolvimento) |
| `mise run carga:10` | Carrega os 10% finais dos 3 anos (só para desenvolvimento) |
| `mise run entrega` | Junta `src/sql/*.sql` em `src/entrega.sql` |
| `mise run entrega:testar` | Gera a entrega e executa ela num banco vazio |

## Dados

Os CSVs não estão no repositório (cada um tem entre 135 e 153 MB). Baixe de
[StackExchange/Survey, packages/archive](https://github.com/StackExchange/Survey/tree/main/packages/archive)
e salve em `src/data/` com estes nomes:

| Ano | Respostas | Esquema | Colunas | Registros |
|---|---|---|---|---|
| 2023 | `survey_2023.csv` | `survey_2023_schema.csv` | 84 | 89.184 |
| 2024 | `survey_2024.csv` | `survey_2024_schema.csv` | 114 | 65.437 |
| 2025 | `survey_2025.csv` | `survey_2025_schema.csv` | 172 | 49.191 |

Em cada pasta de ano do repositório do Stack Overflow, `results.csv` vira `survey_AAAA.csv` e `schema.csv` vira `survey_AAAA_schema.csv`.

Os arquivos estão no Git LFS: use o botão "Download raw file" do GitHub, ou `curl -L` com a URL `github.com/StackExchange/Survey/raw/refs/heads/main/packages/archive/AAAA/results.csv`. Um arquivo de 130 bytes é o ponteiro do LFS, não os dados.

Pontos de atenção:
- O CSV de 2025 tem 49.191 registros em 53.922 linhas, porque campos de texto livre têm quebra de linha. Para dividir em 90% e 10%, contar registros, não linhas.
- O CSV de 2025 começa com BOM e tem todos os campos entre aspas.

A pasta `src/data/` é montada no container como `/dados` (somente leitura), então no SQL o caminho é `/dados/survey_2023.csv`.

### Caminho dos CSVs

O `entrega.sql` é o único arquivo que o professor recebe, então ele **não depende de nenhuma pasta deste projeto**. As funções de carga **recebem o caminho do arquivo**:

```sql
SELECT original.carga_original(2023, '90', '/caminho/no/servidor/survey_2023.csv');  -- 90% primeiros
SELECT original.carga_original(2023, '10');                                          -- 10% finais, sem arquivo
```

O `COPY` roda **no servidor** do banco: o caminho precisa existir na máquina do servidor, e o usuário do banco precisa de permissão de leitura nele (superusuário, ou o papel `pg_read_server_files`). O `/dados` que aparece neste repositório é só do Docker daqui (`src/data/` montada no container) e fica apenas nas tarefas `carga:90` e `carga:10` do `mise.toml`.

## Decisões de modelagem e padronização

O desenho completo (MER, diagrama de classes, as 7 tabelas, um exemplo e as tabelas de padronização) está em [docs/modelagem.pdf](docs/modelagem.pdf).

- **Schemas:** `original` (as tabelas `survey_AAAA`, as de apoio `stg_AAAA` e as funções de carga) e `integrado` (o esquema integrado e as funções do item 3). Dentro das funções os nomes sempre levam o schema, para funcionar em qualquer sessão, inclusive quando um trigger dispara.
- **Esquema integrado:** `ano`, `resposta`, `modalidade_trabalho`, `areas`, `linguagem` e as ligações `resposta_area` e `resposta_linguagem`. A chave de `resposta` é `(ano, response_id)`, porque o `response_id` recomeça em 1 a cada ano. Ids são `integer`, e o `ano` é `smallint`.
- **Sem resposta:** o CSV escreve `NA`. Na integrada vira `NULL` (modalidade) ou nenhuma linha de ligação (área e linguagem).
- **Modalidade:** os 6 textos de `RemoteWork` viram `remoto`, `hibrido` ou `presencial`. Os três tipos de híbrido de 2025 e o "Your choice" entram em `hibrido`.
- **Áreas:** os 49 tipos de `DevType` viram 18 áreas (Backend, Frontend, FullStack, Mobile, Jogos, QA, Desenvolvedor, Ciencia de Dados, Inteligencia Artificial, Banco de Dados, DevOps, Infraestrutura, Ciberseguranca, IHC, Gestao, Pesquisa, Estudante, Outros). A tabela completa está no comentário da função `padronizar_area`.
- **Linguagens:** das 56 grafias, só uma muda: `Cobol` (2023 e 2024) vira `COBOL` (2025).
- **Valores fixos** (modalidades e áreas) são escritos em português, sem acento. Os nomes de linguagem ficam como no CSV.

## Funções do item 3

Todas no schema `integrado`:

```
carregar_integrada()               percorre os 3 anos
  └─ integrar_resposta(...)        processa UMA pessoa de UM ano (os triggers do item 4 reaproveitam)
       ├─ limpar(texto)            tira espaços; 'NA' e vazio viram NULL
       ├─ padronizar_modalidade()  textos de RemoteWork viram remoto, hibrido ou presencial
       ├─ padronizar_area()        tipo de dev do CSV vira uma das 18 áreas
       ├─ padronizar_linguagem()   Cobol vira COBOL
       ├─ id_area(nome)            devolve o id, criando a área se ainda não existe
       └─ id_linguagem(nome)       idem para linguagem
```

`integrar_resposta` é idempotente: se a resposta já existe, apaga a antiga (o `ON DELETE CASCADE` leva as ligações) e grava de novo. Em teste com 15.000 linhas reais dos 3 anos, as contagens bateram com um cálculo feito em bloco, e a carga completa estima cerca de 1 minuto.

## Convenções do código SQL

- **Schema sempre explícito** nas funções (`integrado.limpar(...)`, `original.survey_2023`).
- **Prefixos:** `p_` para parâmetros e `v_` para variáveis locais. Evita o erro `column reference "nome" is ambiguous` quando a variável tem o mesmo nome de uma coluna.
- **Cabeçalho de cada função:** `descrição`, `entrada` e `saida`, nessa ordem.
- **`LANGUAGE plpgsql;`** no fim da função, depois do `$$`.
- **`CASE` com `LIKE`:** vence o primeiro `WHEN` que casa, então a ordem importa (`Database` antes de `Data`; IHC e Pesquisa antes de `Data`). Para palavras usa-se o texto em maiúsculas (`v_maiusculo`); siglas curtas (`AI`, `UI`, `QA`) e `Scientist` usam o texto original, senão `AI` casaria com `Blockchain` e `UI` com `C-Suite`.
- **Ids novos:** primeiro `SELECT`, e só `INSERT` se não achou. Um `INSERT ... ON CONFLICT DO NOTHING` na frente gasta um número do contador mesmo sem inserir, abre buracos nos ids e estoura o contador de um `smallint` (32.767) numa carga de cerca de 180 mil chamadas.
- **Mudar o tipo de retorno ou de um parâmetro** de uma função exige `DROP FUNCTION nome(tipos)` antes do `CREATE OR REPLACE`. Mudar só o corpo não exige.
- **Contadores de `id`** não voltam com `ROLLBACK`. Depois de testes, rodar `mise run sql src/sql/02-integracao.sql` (com as tabelas vazias) zera tudo.

## Arquivos gerados

`src/sql/01-originais.sql` é **gerado** por `src/ferramentas/gerar_originais.py` (`mise run gerar:originais`), a partir do cabeçalho dos CSVs. Para mudar algo nele, edite o gerador e rode a tarefa de novo: edições à mão no `.sql` se perdem na próxima geração. O `src/entrega.sql` também é gerado (`mise run entrega`).

## Como testar as funções

No console (`mise run psql`), depois de carregar o arquivo (`mise run sql src/sql/03-funcoes_carga.sql`):

```sql
SELECT integrado.limpar('NA'), integrado.limpar('  oi '), integrado.limpar(''), integrado.limpar(NULL);   -- NULL, oi, NULL, NULL
SELECT integrado.padronizar_modalidade('Remote'), integrado.padronizar_modalidade('Your choice (very flexible, you can come in when you want or just as needed)');
SELECT integrado.padronizar_area('Developer, back-end'), integrado.padronizar_area('Blockchain');   -- Backend, Outros
SELECT integrado.padronizar_linguagem('Cobol'), integrado.padronizar_linguagem('Python');           -- COBOL, Python

-- uma pessoa de ponta a ponta (desfazer com ROLLBACK):
BEGIN;
SELECT integrado.integrar_resposta(2025, '7', 'Hybrid (some remote, leans heavy to in-person)',
                         'Developer, back-end;Designer', 'Python;SQL');
SELECT * FROM integrado.resposta;            -- (2025, 7, 2): modalidade_id 2 = hibrido
SELECT * FROM integrado.resposta_area;       -- (2025, 7, 1) e (2025, 7, 2): Backend e IHC
SELECT * FROM integrado.resposta_linguagem;  -- Python e SQL
ROLLBACK;
```

Para os 100% dos dados, as tabelas de apoio `original.stg_AAAA` guardam o CSV inteiro enquanto os 10% finais não são carregados.

## Estrutura

```
.
├── compose.yaml        PostgreSQL 18 em container
├── mise.toml           variáveis de conexão e tarefas
├── mise.local.toml     senha do banco (fora do git, modelo em mise.local.toml.example)
├── docs/               especificação, modelagem (modelagem.pdf) e material de apoio
└── src/
    ├── sql/            os 6 scripts, um por item da especificação
    ├── ferramentas/    gerar_originais.py, que escreve o 01-originais.sql
    ├── data/           CSVs do survey (fora do git)
    └── entrega.sql     arquivo único de entrega (gerado)
```

## Comandos úteis do Docker

| Comando | O que faz |
|---|---|
| `docker compose ps -a` | Lista os containers, inclusive os parados |
| `docker compose logs db` | Mostra o log do banco |
| `docker compose down` | Remove o container, mantendo o volume |
| `docker compose down -v` | Remove o container **e os dados** |

## Créditos e licença dos dados

Os dados são do *Stack Overflow Developer Survey*, Stack Exchange Inc., publicados sob a
[Open Database License (ODbL) 1.0](https://opendatacommons.org/licenses/odbl/1-0/), com o conteúdo
de cada célula sob a [Database Contents License (DbCL) 1.0](https://opendatacommons.org/licenses/dbcl/1-0/).
Fonte: [StackExchange/Survey](https://github.com/StackExchange/Survey/tree/main/packages/archive).
Este repositório não redistribui os CSVs.
