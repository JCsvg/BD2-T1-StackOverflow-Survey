# Integração de Dados do Stack Overflow

O website Stack Overflow realiza surveys anuais com seus usuários e disponibiliza os dados para download. Nos dados de anos diferentes, há atributos que se repetem em diferentes surveys, mas nem sempre com valores 100% compatíveis, o que exige uma integração e padronização para realizar análises.

https://github.com/StackExchange/Survey/tree/main/packages/archive

A tarefa deste trabalho é carregar em um SGBD Oracle ou PostgreSQL, os conjuntos de dados de, pelo menos, 3 anos diferentes e realizar as seguintes ações.

1. Para cada ano escolhido, crie uma tabela com o esquema do ano correpondente e carregue as 90% primeiras tuplas do arquivo do survey do ano nesta tabela.

2. Escolha alguns atributos de interesse comuns aos dados anos diferentes escolhidos e crie uma nova tabela com um esquema normalizado contendo esses atributos, de forma a integrar os esquemas das 3 tabelas.

   a. Os atributos devem ser escolhidos de forma a responder às consultas a serem implementadas depois (vide item 5 a seguir).

   b. A criação do esquema normalizado deve utilizar instruções SQL/DDL comuns (e.g., CREATE TABLE, constraints, etc.).

   c. Quando preciso, crie tabelas com valores para eliminar redundâncias usando integridade referencial; há alguns atributos com múltiplos valores, tipicamente separados por “;” que precisam ser colocados na 1FN; etc.).

   d. Quando preciso, transforme os dados que tenham o mesmo significado mas que estejam escritos de forma diferente. Este caso ocorre frequentemente quando o atributo é de texto de preenchimento livre. Por exemplo, suponha que deseje identificar respostas que utilizaram uma palavra específica no texto da resposta (e.g., identificar desenvolvedores iniciantes – LIKE ‘%beginner%).

3. Transporte/copie os dados dos atributos escolhidos das tabelas originais para a tabela integrada, padronizando os dados, eliminando divergências nos valores, etc.

   a. O transporte de dados deve ser feita por meio de procedimentos/funções PL/SQL (Oracle) ou PL/pgSQL (PostgreSQL) que, ao serem invocados, devem realizar a carga dos dados no esquema normalizado.

4. Crie triggers que disparem a atualização de dados carregados nas tabelas originais na tabela integrada.

   a. As funções invocadas pelos triggers podem usar as funções implementadas no item 3 ou adaptações delas.

5. Carregue as 10% tuplas que não foram carregadas inicialmente nas tabelas originais e verifique se o processo de integração funcionou corretamente, com o disparo dos triggers para transportar os dados para a tabela integrada, fazendo as transformações necessárias.

6. Crie, pelo menos, 2 consultas que mostrem análises relevantes envolvendo os dados da tabela integrada (e.g., contagens agrupadas por diferentes critérios, análise de tendências, top-k elementos por ano, etc.).

   a. Espera-se que as consultas envolvam um número de joins, funções de agregação, condições de seleção, etc.

**Entrega:** a implementação desenvolvida deverá ser reunida em um único arquivo texto/script, que deve ser submetido na tarefa no Classroom.
