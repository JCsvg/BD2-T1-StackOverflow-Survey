# Guia completo: `mise.toml` do zero

Objetivo: depois de ler este guia, você consegue escrever sozinho o `mise.toml` deste trabalho, que guarda as variáveis de conexão com o banco num lugar só e transforma os comandos repetitivos (subir o banco, rodar os SQL, gerar o `entrega.sql`) em tarefas com nome.

O guia explica cada peça com exemplos isolados. O arquivo final você monta, seguindo o checklist da seção 11. Leia antes o `guia-compose.md`: o mise aqui serve principalmente para alimentar o compose e o `psql`.

Versão conferida nesta máquina em 08/10/2026: mise 2026.9.4. Todos os exemplos de sintaxe deste guia foram executados nessa versão.

---

## 1. O que o mise faz

Um arquivo `mise.toml` na raiz do projeto, com até três papéis independentes. Você pode usar só um deles.

| Seção | Papel | Substitui | Neste trabalho |
|---|---|---|---|
| `[tools]` | Instala e fixa versões de ferramentas (python, node...) só para este projeto | pyenv, nvm, asdf | Opcional (seção 5) |
| `[env]` | Define variáveis de ambiente que existem enquanto você está na pasta | `export` manual, direnv | **Sim**, é o centro |
| `[tasks]` | Comandos com nome, rodados com `mise run nome` | Makefile, scripts soltos como o seu `run.sh` | **Sim** |

**Onde achar:** mise.jdx.dev. Menu lateral: "Getting Started", "Configuration", "Environments", "Tasks", "Dev Tools".

---

## 2. Como o mise está ligado nesta máquina

O Omarchy já ativa o mise no bash interativo (`/usr/share/omarchy/default/bash/init` faz `eval "$(mise activate bash)"`). Você não precisa configurar nada.

O que "ativado" significa na prática: toda vez que você troca de pasta no terminal, o mise procura `mise.toml` nessa pasta e nas de cima, e:
- coloca as ferramentas de `[tools]` no `PATH`;
- exporta as variáveis de `[env]`;
- ao sair da pasta, desfaz.

Teste rápido, depois de criar o arquivo com uma variável qualquer:

```
cd ~/Projects/Codespace/B2T1
echo $MINHA_VAR      # imprime o valor
cd ~
echo $MINHA_VAR      # vazio
```

**Importante para o VS Code:** o terminal integrado é um bash interativo, então ativa. Mas extensões do VS Code (ex.: uma extensão de SQL que conecta no banco) **não** passam pelo bash e não veem as variáveis do mise. Para elas, configure a conexão na própria extensão.

### 2.1 `mise trust`

Na primeira vez que o mise encontra um `mise.toml` (ou depois que ele muda de um jeito relevante), ele recusa carregar e pede:

```
mise ERROR ... is not trusted. Trust it with `mise trust`.
```

Isso é proteção: um `mise.toml` pode rodar comandos, então o mise não executa arquivo de repositório alheio sem você autorizar. Rode `mise trust` na pasta do projeto. Não é erro do seu arquivo.

---

## 3. TOML: o mínimo que você precisa

TOML é o formato do arquivo. Mais rígido que YAML e **sem dependência de indentação**, o que evita a maior fonte de erro do compose.

### 3.1 Regras

1. `chave = valor`. Espaços em volta do `=` são opcionais, mas use por legibilidade.
2. Texto **sempre** entre aspas: `"texto"`. Número e booleano sem aspas: `5433`, `true`.
3. `[secao]` abre uma seção. Tudo abaixo pertence a ela até o próximo `[...]`.
4. `[secao.sub]` abre uma subseção. `[tasks.up]` é a task `up` dentro de `tasks`.
5. Lista: `["a", "b"]`.
6. Tabela em uma linha (inline table): `{ chave = "valor", outra = true }`.
7. `#` começa comentário.
8. Uma chave não pode ser definida duas vezes na mesma seção. Erro: `duplicate key`.

### 3.2 Tipos de texto

| Forma | Exemplo | Quando usar |
|---|---|---|
| Aspas duplas | `"psql -f arq.sql"` | Padrão. `\n`, `\"` e `\\` são interpretados |
| Aspas simples | `'echo ${VAR}'` | Literal, nada é interpretado. Bom para comandos com `\` ou `"` |
| Três aspas duplas | `"""` ... `"""` | Texto de várias linhas |
| Três aspas simples | `'''` ... `'''` | Várias linhas, literal. **O melhor para scripts de task** |

### 3.3 Chave com ponto

`_.file = ".env"` é o mesmo que escrever dentro de uma subtabela `_` a chave `file`. Você vai ver isso no `[env]`. Não precisa entender a fundo, só reconhecer.

**Onde achar:** toml.io/pt/v1.0.0 (a especificação tem versão em português e é curta, dá para ler inteira em 15 minutos).

---

## 4. `[env]`: variáveis de ambiente

### 4.1 Por que este é o centro do trabalho

Três programas precisam das mesmas informações de conexão:

| Programa | Lê |
|---|---|
| `docker compose` | `${VAR}` no `compose.yaml` |
| `psql` (no seu PC) | `PGHOST`, `PGPORT`, `PGUSER`, `PGPASSWORD`, `PGDATABASE` |
| scripts Python, se houver | `os.environ["..."]` |

Sem mise, você repete porta, usuário e senha em três lugares e eles divergem. Com mise, ficam **uma vez** no `[env]`.

### 4.2 As variáveis que o `psql` lê sozinho

O `psql` (e qualquer programa que use a libpq, inclusive `psycopg` no Python) lê estas variáveis automaticamente. Com elas definidas, `psql` sem argumento nenhum já conecta no container.

| Variável | Equivale à flag | Valor para este trabalho |
|---|---|---|
| `PGHOST` | `-h` | `localhost` (sem ela, o `psql` tenta o socket do Postgres nativo, não o container) |
| `PGPORT` | `-p` | A porta do **lado esquerdo** do `ports:` do compose |
| `PGUSER` | `-U` | O mesmo de `POSTGRES_USER` (ou `postgres`, o padrão) |
| `PGPASSWORD` | (não tem flag) | A mesma de `POSTGRES_PASSWORD` |
| `PGDATABASE` | `-d` | O mesmo de `POSTGRES_DB` (ou `postgres`) |

**Onde achar:** postgresql.org/docs/current/libpq-envars.html. A lista completa tem umas 30 variáveis; as cinco acima bastam.

A ideia de amarração: os nomes **do mise** são os `PG*` (porque o `psql` lê sem configuração), e o **compose** traduz para os `POSTGRES_*` que a imagem espera:

```
mise.toml [env]          compose.yaml                         container
PGPASSWORD = "..."  ──►  POSTGRES_PASSWORD: ${PGPASSWORD}  ──► POSTGRES_PASSWORD
PGPORT = "..."      ──►  "${PGPORT}:5432"
```

### 4.3 Sintaxe básica

```toml
[env]
NOME = "valor"
OUTRA = "123"
```

Use texto (com aspas) mesmo para números. Variável de ambiente é sempre texto no fim.

Conferir: `mise env` imprime tudo o que o mise exporta. É o equivalente do `docker compose config`: **rode depois de cada edição**.

### 4.4 Templates: valores calculados

Dentro dos valores dá para usar `{{ ... }}` (motor de template Tera):

| Template | Vira |
|---|---|
| `{{ config_root }}` | Caminho absoluto da pasta onde está o `mise.toml` |
| `{{ env.HOME }}` | Valor de uma variável que já existe |
| `{{ env.USER }}` | Seu usuário |

Exemplo:
```toml
[env]
DADOS = "{{ config_root }}/src/data"
```

Útil para caminhos que precisam ser absolutos independente de onde você roda o comando.

**Onde achar:** mise.jdx.dev, página "Templates".

### 4.5 Chaves especiais (começam com `_.`)

| Chave | O que faz |
|---|---|
| `_.file = ".env"` | Lê variáveis de um arquivo `.env` (formato `NOME=valor`, uma por linha) |
| `_.path = ["./bin"]` | Acrescenta pastas ao `PATH` |
| `_.source = "./script.sh"` | Executa um script bash e importa as variáveis que ele exportar |
| `_.python.venv = {...}` | Cria e ativa um venv Python (seção 5.3) |

### 4.6 Senha: onde guardar

A senha de um banco local de trabalho acadêmico não é um segredo real, mas é bom hábito não versioná-la. Três opções, da mais simples para a mais organizada:

| Opção | Como | Vai para o git? |
|---|---|---|
| Direto no `mise.toml` | `PGPASSWORD = "..."` no `[env]` | Sim |
| Arquivo `.env` | `_.file = ".env"` no `mise.toml`, a senha no `.env`, `.env` no `.gitignore` | Não |
| `mise.local.toml` | Um segundo arquivo, ao lado, com seu próprio `[env]`. O mise junta os dois, e o `.local` vence em caso de conflito | Não, se você puser `mise.local.toml` no `.gitignore` |

Conferido aqui: com `PGPASSWORD` no `mise.local.toml`, `mise env` mostra o valor dele.

Vantagem do `.env`: o **compose também lê o `.env` sozinho** (ver guia do compose, seção 9.2). Então `docker compose up` funciona mesmo num terminal sem mise. Vantagem do `mise.local.toml`: tudo em TOML, um formato só.

Opcional: `PGPASSWORD = { value = "...", redact = true }` faz o mise esconder o valor em saídas de log das tasks.

Decisão sua. Se o trabalho for em grupo, a escolha afeta os colegas: com `.env` ou `.local`, cada um cria o seu, e vale deixar um `.env.example` versionado mostrando quais variáveis existem.

**Onde achar:** mise.jdx.dev, "Environments" (`_.file`, `redact`) e "Configuration" (seção sobre arquivos `.local` e a ordem em que o mise junta os arquivos).

---

## 5. `[tools]`: ferramentas (opcional neste trabalho)

### 5.1 Precisa?

Para o caminho SQL puro: **não**. `psql` já está instalado no sistema (`/usr/bin/psql`) e o Postgres roda no container.

Pode precisar se você decidir usar Python para algo que SQL e bash fazem mal, como:
- dividir os CSVs em 90% / 10% respeitando campos com quebra de linha dentro de aspas (os surveys do Stack Overflow têm respostas de texto livre; `head -n` em bash corta no meio de um registro se houver quebra de linha dentro de um campo);
- inspecionar colunas e valores distintos com pandas antes de desenhar o esquema normalizado.

Alternativa sem Python para a divisão: carregar o CSV inteiro numa tabela temporária e mover 90% com SQL. Decisão sua; as duas são defensáveis.

### 5.2 Sintaxe

```toml
[tools]
python = "3.13"
```

| Forma da versão | Significado |
|---|---|
| `"3.13"` | Última 3.13.x disponível |
| `"3.13.2"` | Exatamente essa |
| `"latest"` | A mais nova, muda com o tempo. Evite em projeto que outra pessoa vai rodar |

Comandos:

| Comando | Faz |
|---|---|
| `mise use python@3.13` | Escreve a linha no `mise.toml` **e** instala |
| `mise install` | Instala tudo o que o `mise.toml` pede |
| `mise ls` | O que está instalado e de qual arquivo veio |
| `mise ls-remote python` | Versões disponíveis |
| `mise registry` | Todas as ferramentas que o mise conhece pelo nome curto |
| `mise search postgres` | Busca no registry |
| `mise which python` | Qual executável está sendo usado |

Note que você já tem ferramentas globais em `~/.config/mise/config.toml` (java 17, node, flutter...). O `mise.toml` do projeto **soma** a essas, e se as duas definirem a mesma ferramenta, a do projeto vence dentro da pasta.

### 5.3 venv do Python

Se usar Python com bibliotecas (pandas, psycopg), use um venv para não instalar no sistema:

```toml
[tools]
python = "3.13"

[env]
_.python.venv = { path = ".venv", create = true }
```

| Opção | Significado |
|---|---|
| `path` | Pasta do venv. `.venv` é o padrão da comunidade, e o VS Code acha sozinho |
| `create = true` | Cria se não existir. Sem isso, o mise só ativa um que já exista |

Conferido aqui: ao entrar na pasta, o mise imprime `mise creating venv ... at: .venv` e `which python` passa a apontar para `.venv/bin/python`. Daí em diante `pip install pandas` instala no venv, sem `source .venv/bin/activate`.

Coloque `.venv/` no `.gitignore`. Para registrar as bibliotecas: `pip freeze > requirements.txt`, e uma task para instalar (seção 6).

**Onde achar:** mise.jdx.dev, "Dev Tools" e a página "Python" (em "Languages").

---

## 6. `[tasks]`: comandos com nome

### 6.1 Por que

Hoje você tem o `run.sh` com um `case` para escolher o comando. As tasks do mise fazem o mesmo com menos código, e ganham: listagem automática com descrição, dependência entre tarefas, argumentos com ajuda, e as variáveis do `[env]` já carregadas.

### 6.2 Sintaxe mínima

```toml
[tasks.ola]
description = "Exemplo"
run = "echo olá"
```

Rodar: `mise run ola` (ou o atalho `mise r ola`). Listar: `mise tasks`.

O nome da task é o que vem depois de `tasks.`. Pode ter `-` e `:` (ex.: `[tasks."db:up"]`, com aspas por causa do `:`). Nomes com `:` são uma convenção para agrupar (`db:up`, `db:down`, `db:psql`).

### 6.3 Os campos

| Campo | Tipo | O que faz |
|---|---|---|
| `run` | texto ou lista de textos | O comando. Lista roda cada item em sequência, para no primeiro erro |
| `description` | texto | Aparece em `mise tasks` |
| `depends` | lista | Tasks que rodam **antes**. `depends = ["up"]` |
| `depends_post` | lista | Tasks que rodam **depois** |
| `dir` | texto | Pasta em que o comando roda. Padrão: a pasta do `mise.toml` |
| `env` | tabela | Variáveis só desta task: `env = { PGDATABASE = "outro" }` |
| `alias` | texto ou lista | Nome curto alternativo |
| `usage` | texto | Declara argumentos (seção 6.5) |
| `confirm` | texto | Pergunta antes de rodar. Bom para tarefas destrutivas |
| `sources` / `outputs` | listas de caminhos | Se nenhum `source` mudou desde o último `output`, a task é pulada |
| `quiet` | booleano | Não imprime o comando antes de rodar |
| `hide` | booleano | Some do `mise tasks` |

Ver tudo sobre uma task: `mise tasks info nome`. Validar todas: `mise tasks validate`.

### 6.4 `run` com vários comandos

Lista:
```toml
run = [
  "echo primeiro",
  "echo segundo",
]
```

Bloco de script (melhor quando tem `if`, laço, variáveis):
```toml
run = '''
for f in src/sql/*.sql; do
  echo "rodando $f"
done
'''
```

Cada task roda em `bash` por padrão. Diferença importante: na **lista**, cada item é um shell separado, então uma variável criada no primeiro item não existe no segundo. No **bloco**, é um shell só.

### 6.5 Argumentos

Para uma task que recebe um nome de arquivo:

```toml
[tasks.exemplo]
usage = 'arg "<arquivo>" help="arquivo SQL a executar"'
run = 'echo "vou rodar ${usage_arquivo?}"'
```

`mise run exemplo src/sql/01-originais.sql` imprime `vou rodar src/sql/01-originais.sql`.

| Parte | Significado |
|---|---|
| `arg "<arquivo>"` | Argumento obrigatório chamado `arquivo`. `[arquivo]` com colchetes seria opcional |
| `help="..."` | Texto mostrado em `mise run exemplo --help` |
| `${usage_arquivo}` | O valor chega como variável `usage_` + nome |
| `?` em `${usage_arquivo?}` | Aborta se vazio. Recomendado |

Note as **aspas simples** no `usage` e no `run`: o conteúdo tem aspas duplas e `$`, e aspas simples em TOML deixam tudo literal.

Sintaxe antiga que você vai encontrar na internet: `{{arg(name="arquivo")}}` dentro do `run`. Funciona, mas está obsoleta. Use `usage`.

**Onde achar:** mise.jdx.dev, "Tasks", subpágina "Task Arguments". A sintaxe do `usage` tem página própria em usage.jdx.dev.

### 6.6 Dependências

```toml
[tasks.a]
run = "echo A"

[tasks.b]
depends = ["a"]
run = "echo B"
```

`mise run b` imprime A e depois B. Visualizar a árvore: `mise tasks deps`.

Uso natural aqui: uma task que roda SQL depende da task que sobe o banco. Se o banco já estiver no ar, `docker compose up -d --wait` não faz nada e retorna rápido, então não tem custo repetir.

Cuidado: tasks em `depends` que não dependem entre si **rodam em paralelo**. Se a ordem importa (rodar `01` antes de `02`), não ponha as duas como dependências da mesma task; ponha em sequência num `run` ou encadeie com `depends`.

### 6.7 `psql` dentro de tasks: as flags que importam

Quando a task roda SQL, estas flags evitam surpresas:

| Flag | Faz |
|---|---|
| `-f arquivo.sql` | Executa o arquivo |
| `-v ON_ERROR_STOP=1` | **Para no primeiro erro.** Sem isso, o `psql` segue executando as linhas seguintes depois de um erro e termina com código 0, e a task parece ter dado certo |
| `-1` (ou `--single-transaction`) | Roda o arquivo inteiro numa transação. Erro desfaz tudo |
| `-c "SQL"` | Executa um comando direto |
| `-X` | Ignora o seu `~/.psqlrc`, para o resultado não depender da sua configuração pessoal |
| `-e` | Mostra cada comando antes do resultado. Útil para ver os triggers disparando |

**Onde achar:** postgresql.org/docs/current/app-psql.html, seções "Options" e "Variables" (`ON_ERROR_STOP`).

### 6.8 Tasks em arquivos separados (alternativa)

Em vez de `run` no TOML, cada task pode ser um script em `mise-tasks/nome` (ou `.mise/tasks/nome`), executável, com comentários especiais no topo (`#MISE description="..."`). Vale quando o script passa de 15 ou 20 linhas. Para este trabalho, TOML basta.

Criar uma: `mise tasks add --file nome -- comando`.

**Onde achar:** mise.jdx.dev, "Tasks", subpáginas "TOML Tasks" e "File Tasks".

---

## 7. Migrar o `run.sh`

O `run.sh` hoje tem uma tarefa útil: concatenar `src/sql/*.sql` em `src/entrega.sql`. Ela vira uma task. Peças que você vai precisar, todas explicadas acima:

- `description` dizendo o que faz;
- `run` com o mesmo `cat`;
- opcional: `sources` apontando para os `.sql` e `outputs` para o `entrega.sql`, para o mise pular quando nada mudou.

Detalhe: `cat a.sql b.sql` cola o fim de um arquivo no começo do próximo. Se um `.sql` não terminar com quebra de linha, a última linha dele gruda na primeira do seguinte e o script final quebra. Formas de evitar: garantir quebra de linha no fim de cada arquivo (o VS Code tem a opção `files.insertFinalNewline`), ou fazer um laço que imprime um comentário com o nome do arquivo antes de cada um, o que ainda deixa o `entrega.sql` mais legível para quem corrige.

Depois que a task funcionar, o `run.sh` pode ser apagado. Decisão sua.

---

## 8. Que tasks este trabalho pede

Não é o arquivo pronto, é a lista de perguntas para você decidir quais criar. Cada linha mapeia um item da especificação ou uma rotina.

| Necessidade | Pergunta para decidir | Comando que a task chamaria |
|---|---|---|
| Subir o banco | Quer esperar o healthcheck? | `docker compose up -d` com ou sem `--wait` |
| Derrubar | Separar "derrubar" de "zerar"? Zerar com `confirm`? | `docker compose down`, `down -v` |
| Abrir o console | | `psql` (as variáveis do `[env]` fazem o resto) |
| Item 1: criar tabelas originais e carregar 90% | Um arquivo por ano ou um só? Como dividir 90/10 (seção 5.1)? | `psql -v ON_ERROR_STOP=1 -f ...` |
| Itens 2 e 3: esquema integrado e funções de carga | | idem |
| Item 4: triggers | | idem |
| Item 5: carga dos 10% | Quer ver os triggers agindo? (`-e`, e uma consulta de contagem antes e depois) | idem |
| Item 6: consultas | | idem |
| Rodar tudo do zero | Encadear com `depends` ou um laço? | zerar, subir, rodar os arquivos em ordem |
| Gerar a entrega | | o `cat` do `run.sh` |
| Testar a entrega | O `entrega.sql` roda sozinho num banco vazio? É o que o professor vai fazer | zerar, subir, `psql -f src/entrega.sql` |

A última linha é a mais importante e a mais esquecida: a entrega é **um arquivo só**. Testar o arquivo concatenado num banco limpo é a única forma de saber se ele funciona fora da sua máquina.

---

## 9. Comandos do dia a dia

| Comando | Faz |
|---|---|
| `mise trust` | Autoriza o `mise.toml` da pasta |
| `mise env` | Mostra as variáveis exportadas. **Rode depois de editar o `[env]`** |
| `mise tasks` | Lista as tasks com descrição |
| `mise tasks info nome` | Detalhe de uma task |
| `mise tasks validate` | Procura erros nas tasks |
| `mise tasks deps` | Árvore de dependências |
| `mise run nome [args]` | Executa |
| `mise run` (sem nome) | Abre um seletor interativo, ou roda a task `default` se existir |
| `mise run nome --help` | Ajuda da task (mostra os argumentos do `usage`) |
| `mise exec -- comando` | Roda um comando com o ambiente do mise, mesmo fora de shell ativado |
| `mise ls` | Ferramentas ativas |
| `mise doctor` | Diagnóstico da instalação |
| `mise cfg` | Quais arquivos de configuração estão valendo nesta pasta, em ordem |
| `mise <comando> --help` | Ajuda de qualquer comando |

---

## 10. Diagnóstico: sintoma, causa, o que fazer

| Sintoma | Causa provável | Como confirmar / resolver |
|---|---|---|
| `is not trusted` | Arquivo novo ou alterado | `mise trust` |
| `TOML parse error ... expected` | Texto sem aspas, colchete não fechado | A mensagem aponta linha e coluna |
| `duplicate key` | Mesma chave duas vezes na seção, ou `[tasks.x]` repetido | Procure o nome no arquivo |
| Variável não aparece no `echo` | Shell não ativado, ou você está fora da pasta | `mise env` mostra? Se sim, o problema é o shell; abra um terminal novo |
| `mise env` não mostra a variável | Erro no `[env]` ou arquivo não confiável | `mise cfg` para ver se o arquivo está sendo lido |
| `psql` tenta `/run/postgresql/.s.PGSQL.5432` | Falta `PGHOST` | Defina `PGHOST = "localhost"` |
| `psql: password authentication failed` | `PGPASSWORD` diferente da gravada no volume | Lembre: o Postgres só lê a senha na criação do volume (guia do compose, seção 6.2) |
| Task "deu certo" mas o SQL tinha erro | `psql` sem `ON_ERROR_STOP` | Seção 6.7 |
| `usage_arquivo: parameter null or not set` | Faltou passar o argumento | `mise run nome --help` |
| Ordem dos SQL saiu trocada | Tasks em `depends` rodando em paralelo | Seção 6.6 |
| Compose avisa `variable is not set` | Rodou `docker compose` fora do mise | Use a task, ou `.env` (seção 4.6) |

---

## 11. Checklist para montar o seu

Um item por vez, conferindo antes de avançar.

1. [ ] Li `docs/guia-compose.md` e sei qual porta, usuário, senha e banco o compose vai usar.
2. [ ] `[env]` com as cinco variáveis `PG*`. `mise trust`, depois `mise env` mostra as cinco.
3. [ ] Com o banco no ar (subido à mão pelo compose), `psql -c "SELECT 1"` conecta **sem nenhuma flag**.
4. [ ] Decidi onde fica a senha (seção 4.6) e atualizei o `.gitignore`.
5. [ ] No `compose.yaml`, troquei os valores fixos por `${PG...}`. `docker compose config` mostra os valores certos.
6. [ ] Primeira task: subir o banco. `mise run` dela funciona, `mise tasks` mostra a descrição.
7. [ ] Task de derrubar e de abrir o `psql`.
8. [ ] Task da entrega (migração do `run.sh`, seção 7). Comparei o resultado com o do `run.sh`.
9. [ ] Tasks de rodar SQL, com `ON_ERROR_STOP`. Testei uma com um erro proposital no SQL e confirmei que ela falha.
10. [ ] Decidi se preciso de Python (seção 5.1). Se sim, `[tools]` e venv, e `.venv/` no `.gitignore`.
11. [ ] Task que zera e roda tudo do zero, e task que testa o `entrega.sql` em banco limpo.
12. [ ] `mise tasks validate` sem erro.

---

## 12. Referências

| O quê | Onde |
|---|---|
| Visão geral | mise.jdx.dev |
| Todas as chaves do `mise.toml` e a ordem de leitura dos arquivos | mise.jdx.dev/configuration.html |
| `[env]`, `_.file`, `redact` | mise.jdx.dev/environments/ |
| Templates `{{ }}` | mise.jdx.dev/templates.html |
| Tasks (visão geral) | mise.jdx.dev/tasks/ |
| Campos das tasks em TOML | mise.jdx.dev/tasks/toml-tasks.html |
| Argumentos (`usage`) | mise.jdx.dev/tasks/task-arguments.html e usage.jdx.dev |
| Python e venv | mise.jdx.dev/lang/python.html |
| TOML | toml.io/pt/v1.0.0 |
| Variáveis `PG*` | postgresql.org/docs/current/libpq-envars.html |
| `psql` | postgresql.org/docs/current/app-psql.html |
| Ajuda local | `mise --help`, `mise <comando> --help`, `mise run nome --help` |
| Ativação do mise no Omarchy | `/usr/share/omarchy/default/bash/init` |

O mise lança versão quase todo mês e às vezes muda o nome de uma página. Se um link der 404, use a busca do próprio site (canto superior). Esta máquina tem a 2026.9.4 e já existe a 2026.10.4; para atualizar, `mup` (alias do Omarchy).
