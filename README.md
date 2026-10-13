# BD2-T1: Integração dos surveys do Stack Overflow

Trabalho 1 de Banco de Dados 2 (UEL). Carrega os surveys anuais de desenvolvedores do Stack Overflow de 3 anos (2023, 2024 e 2025) em um PostgreSQL, integra os esquemas diferentes em um esquema normalizado e mantém essa integração atualizada com funções e triggers em PL/pgSQL.

A especificação completa está em [docs/expecificacoes.md](docs/expecificacoes.md).

## O que o trabalho faz

| Item | O que | Arquivo |
|---|---|---|
| 1 | Uma tabela por ano com o esquema original, carregando os primeiros 90% das linhas | `src/sql/01-originais.sql` |
| 2 | Esquema integrado e normalizado (1FN, tabelas de domínio, chaves estrangeiras) | `src/sql/02-integracao.sql` |
| 3 | Funções PL/pgSQL que copiam e padronizam os dados para o esquema integrado | `src/sql/03-funcoes_carga.sql` |
| 4 | Triggers nas tabelas originais que atualizam a tabela integrada | `src/sql/04-triggers.sql` |
| 5 | Carga dos 10% restantes, para verificar que os triggers funcionam | `src/sql/05-carga_10ct.sql` |
| 6 | Pelo menos 2 consultas analíticas sobre os dados integrados | `src/sql/06-consultas.sql` |

A entrega é um único arquivo, `src/entrega.sql`, gerado a partir dos 6 arquivos acima.

**Status:** em andamento. Ambiente e dados prontos, scripts SQL ainda por escrever.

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

A conexão fica no `[env]` do [mise.toml](mise.toml) (host, porta, usuário e banco) e no `mise.local.toml` (a senha, fora do git), e o [compose.yaml](compose.yaml) usa as mesmas variáveis.

### Tarefas do mise

| Comando | O que faz |
|---|---|
| `mise run db:up` | Sobe o banco e espera o healthcheck |
| `mise run db:down` | Para o banco, mantendo os dados |
| `mise run db:zerar` | Apaga o banco inteiro e sobe vazio (pede confirmação) |
| `mise run psql` | Abre o console já conectado |
| `mise run sql <arquivo>` | Executa um arquivo `.sql`, parando no primeiro erro |
| `mise run tudo` | Executa `src/sql/*.sql` em ordem, no banco atual |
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

## Estrutura

```
.
├── compose.yaml        PostgreSQL 18 em container
├── mise.toml           variáveis de conexão e tarefas
├── mise.local.toml     senha do banco (fora do git, modelo em mise.local.toml.example)
├── docs/               especificação e material de apoio
└── src/
    ├── sql/            os 6 scripts, um por item da especificação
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
