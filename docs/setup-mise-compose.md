# Setup do banco: `compose.yaml` e `mise.toml`

Os dois arquivos prontos para este trabalho, com o significado de cada linha. Foram testados numa cópia isolada em 13/10/2026 (mise 2026.9.4, Docker Compose 5.5.1, PostgreSQL 18):

- as 8 tasks passam no `mise tasks validate`;
- `mise run tudo` rodou 3 SQL em ordem, inclusive um `COPY` de CSV;
- um SQL com erro faz a task falhar;
- `mise run entrega:testar` gerou o `entrega.sql` e rodou ele num banco vazio;
- `psql` sem nenhuma flag conectou como `bd2_t2` no banco `bd2`.

Usuário e banco (`bd2_t2` e `bd2`) são os que já estavam no `compose.yaml`, porque o volume `bd2_t1_dados` já existia com eles. A senha não fica no repositório: vai em `mise.local.toml` (ver abaixo).

---

## `compose.yaml`

```yaml
name: bd2_t1

services:
  db:
    image: postgres:18
    environment:
      POSTGRES_USER: ${PGUSER:?rode pelo mise}
      POSTGRES_PASSWORD: ${PGPASSWORD:?defina PGPASSWORD em mise.local.toml}
      POSTGRES_DB: ${PGDATABASE:?rode pelo mise}
    ports:
      - "${PGPORT:?rode pelo mise}:5432"
    volumes:
      - dados:/var/lib/postgresql
      - ./src/data:/dados:ro
    healthcheck:
      test:
        - CMD-SHELL
        - pg_isready -U $${POSTGRES_USER} -d $${POSTGRES_DB}
      interval: 5s
      timeout: 3s
      retries: 10
      start_period: 10s

volumes:
  dados:
```

| Linha | Significado |
|---|---|
| `name: bd2_t1` | Prefixo de tudo o que o Compose cria: container `bd2_t1-db-1`, volume `bd2_t1_dados` |
| `services:` / `db:` | Um container chamado `db`. É esse nome que se usa em `docker compose logs db` |
| `image: postgres:18` | Imagem oficial, versão maior fixa: recebe correções, mas nunca pula para a 19 |
| `environment:` | Variáveis que a **imagem** lê, e só na primeira subida (com o volume vazio) |
| `${PGUSER:?rode pelo mise}` | Lê `PGUSER` do terminal, que o mise preenche. Se não existir, para com a mensagem em vez de subir com valor vazio. O mesmo vale para senha, banco e porta |
| `ports: "${PGPORT}:5432"` | A porta 5433 do seu PC leva até a 5432 de dentro do container |
| `dados:/var/lib/postgresql` | Volume nomeado com os dados do banco. Sobrevive ao `down`. Esse caminho é o da versão 18 (na 17 ou anterior era `/var/lib/postgresql/data`) |
| `./src/data:/dados:ro` | Bind mount: a sua pasta de CSVs aparece como `/dados` dentro do container, só para leitura. No SQL: `COPY tabela FROM '/dados/arquivo.csv' WITH (FORMAT csv, HEADER true);` |
| `healthcheck` | A cada 5 s, roda `pg_isready` lá dentro. Com 10 falhas seguidas, vira `unhealthy`, e falhas nos primeiros 10 s não contam |
| `$${...}` | O `$$` impede que o Compose substitua a variável no seu PC: ela é lida dentro do container |
| `volumes: dados:` (no fim) | Declara o volume usado lá em cima. O nome tem que ser idêntico |

Comparado com a versão anterior do arquivo, corrige três erros:

- `interbal` (o certo é `interval`), que gerava `additional properties 'interbal' not allowed`;
- o `test` com aspas e vírgula no lugar errado, e com `bd2-t1` em vez do usuário;
- `./data`, quando a pasta é `./src/data`.

---

## `mise.toml`

```toml
[env]
PGHOST = "localhost"
PGPORT = "5433"
PGUSER = "bd2_t2"
PGDATABASE = "bd2"
# PGPASSWORD fica em mise.local.toml (fora do git). Modelo: mise.local.toml.example

[tasks."db:up"]
description = "Sobe o Postgres e espera ficar pronto"
run = "docker compose up -d --wait"

[tasks."db:down"]
description = "Para o Postgres, mantendo os dados"
run = "docker compose down"

[tasks."db:zerar"]
description = "APAGA o banco inteiro e sobe vazio"
confirm = "Apagar todos os dados do banco?"
run = [
  "docker compose down -v",
  "docker compose up -d --wait",
]

[tasks.psql]
description = "Abre o console do banco"
depends = ["db:up"]
run = "psql"

[tasks.sql]
description = "Executa um arquivo .sql no banco"
depends = ["db:up"]
usage = 'arg "<arquivo>" help="caminho do arquivo .sql"'
run = 'psql -X -v ON_ERROR_STOP=1 -f "${usage_arquivo?}"'

[tasks.tudo]
description = "Roda src/sql/*.sql em ordem, no banco atual"
depends = ["db:up"]
run = '''
for f in src/sql/*.sql; do
  echo "== $f"
  psql -X -v ON_ERROR_STOP=1 -f "$f" || exit 1
done
'''

[tasks.entrega]
description = "Junta src/sql/*.sql em src/entrega.sql"
run = '''
saida=src/entrega.sql
: > "$saida"
for f in src/sql/*.sql; do
  printf -- '-- ===== %s =====\n' "$(basename "$f")" >> "$saida"
  cat "$f" >> "$saida"
  printf '\n' >> "$saida"
done
echo "gerado: $saida"
'''

[tasks."entrega:testar"]
description = "Gera a entrega e roda ela num banco vazio"
depends = ["entrega", "db:zerar"]
run = 'psql -X -v ON_ERROR_STOP=1 -f src/entrega.sql'
```

### `[env]`

São as 5 variáveis que o `psql` lê sozinho. Elas existem enquanto você está dentro da pasta, e o compose usa as mesmas pelo `${...}`. Por isso usuário, senha, porta e banco ficam escritos num lugar só.

| Variável | Equivale a | Valor |
|---|---|---|
| `PGHOST` | `psql -h` | `localhost`: sem ela, o `psql` tenta o socket de um Postgres local, não o container |
| `PGPORT` | `psql -p` | A porta do lado esquerdo do `ports:` |
| `PGUSER` | `psql -U` | Vira `POSTGRES_USER` no compose |
| `PGPASSWORD` | (sem flag) | Vira `POSTGRES_PASSWORD` no compose |
| `PGDATABASE` | `psql -d` | Vira `POSTGRES_DB` no compose |

### `mise.local.toml` (a senha)

O mise junta o `mise.toml` com o `mise.local.toml` da mesma pasta, e o `.local` vence em caso de conflito. A senha fica só nele, e ele está no `.gitignore`:

```toml
[env]
PGPASSWORD = "sua-senha"
```

O repositório traz o modelo `mise.local.toml.example`. Quem clonar copia para `mise.local.toml` e escolhe a própria senha.

### Partes de uma task

| Campo | Significado |
|---|---|
| `[tasks.nome]` | Define a task. Nome com `:` vai entre aspas: `[tasks."db:up"]` |
| `description` | Texto mostrado em `mise tasks` |
| `run` | O comando. Lista (`[...]`) roda um item por vez e para no primeiro erro. `'''...'''` é um script de várias linhas, rodado em bash |
| `depends` | Tasks que rodam antes. Se o banco já está no ar, `db:up` não faz nada e termina em menos de 1 s |
| `confirm` | Pergunta antes de rodar. Usado nas tasks que apagam dados |
| `usage` | Declara um argumento. O valor chega como `$usage_arquivo` |

### O que cada task faz

| Comando | O que faz |
|---|---|
| `mise run db:up` | Sobe o banco e só devolve o terminal quando ele estiver `healthy` |
| `mise run db:down` | Para o banco, mantendo os dados |
| `mise run db:zerar` | Pergunta antes, depois apaga o volume e sobe vazio |
| `mise run psql` | Abre o console já conectado, sem nenhuma flag |
| `mise run sql src/sql/04-triggers.sql` | Roda um arquivo. Sobe o banco antes (`depends`) |
| `mise run tudo` | Roda `01` a `06` em ordem e para no primeiro erro |
| `mise run entrega` | Substitui o `run.sh`. Põe um comentário com o nome de cada arquivo antes do conteúdo dele |
| `mise run entrega:testar` | Gera a entrega e roda ela num banco zerado, como o professor vai fazer |

### Flags do `psql` nas tasks

- `-v ON_ERROR_STOP=1`: sem isso, o `psql` pula o erro, continua e termina como se tivesse dado certo.
- `-X`: ignora o `~/.psqlrc`, para o resultado não depender de configuração pessoal.
- `-f arquivo`: executa o arquivo.

---

## Depois de colar os dois arquivos

1. Copie `mise.local.toml.example` para `mise.local.toml` e ponha a senha.
2. `mise trust` (só na primeira vez, autoriza o `mise.toml`).
3. `mise run db:up`.
4. `mise run psql`, e dentro dele `SELECT current_user;`. Tem que responder `bd2_t2`.

Se der `password authentication failed`, o volume antigo foi criado com outros valores. Rode `mise run db:zerar`: ele está vazio, então nada se perde.

Para conferir o que o mise exporta: `mise env`. Para conferir o compose já com as variáveis substituídas: `docker compose config`.

## Decisões em aberto

- Se `bd2_t2` era para ser `bd2_t1`, troque no `mise.toml` e rode `mise run db:zerar`.
- O `run.sh` fica redundante com a task `entrega`. Pode ser apagado.
