# 📒 Álbum de Figurinhas — Copa do Mundo 2026

Projeto acadêmico desenvolvido nas disciplinas de **Banco de Dados e Python**, simulando um sistema digital de álbum de figurinhas da Copa do Mundo FIFA 2026. O usuário faz login pelo nome, visualiza o álbum completo, consulta suas figurinhas e identifica quais ainda estão faltando na coleção.

---

## 🗂️ Estrutura do Projeto

```
copa2026/
├── programa.py     # Sistema principal em Python (menu + funções)
└── Copa_expo.sql   # Script SQL de criação do banco de dados
```

---

## 🐍 Parte 1 — Python

### Conexão com o banco de dados

A conexão é estabelecida no início do programa usando `mysql.connector`, com as seguintes configurações:

```python
import mysql.connector

copa_expo = mysql.connector.connect(
    host='localhost',
    user='root',
    password='root',
    database='copa_expo'
)
cursorcp = copa_expo.cursor()
```

> O cursor `cursorcp` é global e reutilizado por todas as funções do sistema para executar os comandos SQL.

---

### Funções do sistema

#### `login()`
Solicita o nome do usuário em loop até encontrar um cadastro válido no banco. Utiliza `fetchone()` para buscar o registro e retorna o `usu_id` do usuário autenticado.

```python
def login():
    while True:
        Nome = input('Digite seu nome:')
        sql = "SELECT * FROM Usuario WHERE usu_nome = %s"
        cursorcp.execute(sql, (Nome,))
        login_correto = cursorcp.fetchone()
        if login_correto:
            print('Seja bem vindo(a)', Nome)
            return login_correto[0]   # retorna usu_id
        else:
            print('Usuário incorreto')
```

---

#### `menu(usuario_logado)`
Exibe o menu principal em loop enquanto o usuário navega pelo sistema. Recebe o `usu_id` do login e o repassa às funções que precisam filtrar dados por usuário.

```
MENU
1- Ver Álbum
2- Minhas figurinhas
3- Figurinhas faltantes
4- Pesquisar figurinha
5- Sair
```

---

#### `ver_album(usu_id)`
Exibe todos os jogadores do álbum com seus respectivos países. Realiza um `INNER JOIN` entre as tabelas `Jogador` e `Selecao` para mostrar o nome, posição, número e seleção de cada jogador.

```python
SELECT jog_nome, jog_pos, jog_num, selecao.sel_pais
FROM Jogador
INNER JOIN Selecao ON Jogador.id_selecao = Selecao.sel_id
```

---

#### `minhas_figurinhas(usu_id)`
Exibe as figurinhas que o usuário logado já possui na sua coleção. Usa **três INNER JOINs** em cadeia partindo de `Colecao`, filtrando pelo `id_usuario` do usuário logado:

```python
SELECT
    Jogador.jog_nome,
    Selecao.sel_pais,
    Figurinha.fig_raridade
FROM Colecao
INNER JOIN Figurinha ON Colecao.id_figurinha = Figurinha.fig_id
INNER JOIN Jogador   ON Figurinha.id_jogador  = Jogador.jog_id
INNER JOIN Selecao   ON Jogador.id_selecao    = Selecao.sel_id
WHERE Colecao.id_usuario = %s
```

Resultado exibido:
```
=== MINHAS FIGURINHAS ===

Jogador: Vinicius Jr. | País: Brasil | Raridade: Lendária
```

---

#### `figurinhas_faltantes(usu_id)`
Mostra as figurinhas que o usuário **ainda não possui**. Utiliza uma subconsulta com `NOT IN` para identificar os `fig_id` que não estão na `Colecao` do usuário:

```python
SELECT
    Jogador.jog_nome,
    Selecao.sel_pais,
    Figurinha.fig_raridade
FROM Figurinha
INNER JOIN Jogador ON Figurinha.id_jogador = Jogador.jog_id
INNER JOIN Selecao ON Jogador.id_selecao   = Selecao.sel_id
WHERE Figurinha.fig_id NOT IN (
    SELECT id_figurinha
    FROM Colecao
    WHERE id_usuario = %s
)
```

---

### Como executar

**1. Instale a dependência:**
```bash
pip install mysql-connector-python
```

**2. Crie o banco de dados** (Parte 2 abaixo).

**3. Execute o programa:**
```bash
python programa.py
```

---

## 🗄️ Parte 2 — Banco de Dados (MySQL)

### Criação do banco

```sql
CREATE DATABASE Copa_expo;
USE Copa_expo;
```

---

### Tabelas

#### `Usuario`
Armazena os usuários do sistema. O login é feito pelo campo `usu_nome`.

| Coluna      | Tipo          | Descrição              |
|-------------|---------------|------------------------|
| `usu_id`    | INT PK AUTO   | Identificador único    |
| `usu_nome`  | VARCHAR(100)  | Nome do usuário        |
| `usu_email` | VARCHAR(150)  | E-mail do usuário      |
| `usu_senha` | VARCHAR(100)  | Senha do usuário       |

---

#### `Selecao`
Armazena as seleções participantes da Copa 2026.

| Coluna      | Tipo         | Descrição                       |
|-------------|--------------|---------------------------------|
| `sel_id`    | INT PK AUTO  | Identificador único             |
| `sel_pais`  | VARCHAR(50)  | Nome do país                    |
| `sel_conf`  | VARCHAR(50)  | Confederação (ex: CONMEBOL, UEFA) |

---

#### `Jogador`
Registra os jogadores vinculados às suas seleções via chave estrangeira.

| Coluna        | Tipo         | Descrição                         |
|---------------|--------------|-----------------------------------|
| `jog_id`      | INT PK AUTO  | Identificador único               |
| `jog_nome`    | VARCHAR(100) | Nome do jogador                   |
| `jog_pos`     | VARCHAR(50)  | Posição (ex: Atacante, Goleiro)   |
| `jog_num`     | INT          | Número da camisa                  |
| `id_selecao`  | INT FK       | Referência a `Selecao(sel_id)`    |

---

#### `Album`
Dados do álbum da edição da Copa 2026.

| Coluna       | Tipo         | Descrição           |
|--------------|--------------|---------------------|
| `alb_id`     | INT PK AUTO  | Identificador único |
| `alb_nome`   | VARCHAR(50)  | Nome do álbum       |
| `alb_edicao` | VARCHAR(50)  | Edição do álbum     |
| `alb_ano`    | YEAR         | Ano da edição       |

---

#### `Figurinha`
Cada figurinha do álbum, associada a um jogador e ao álbum.

| Coluna         | Tipo         | Descrição                          |
|----------------|--------------|------------------------------------|
| `fig_id`       | INT PK AUTO  | Identificador único                |
| `fig_raridade` | VARCHAR(50)  | Raridade (ex: Comum, Rara, Lendária) |
| `id_jogador`   | INT FK       | Referência a `Jogador(jog_id)`     |
| `id_album`     | INT FK       | Referência a `Album(alb_id)`       |

---

#### `Colecao` — Entidade Associativa
Liga `Usuario` e `Figurinha` em uma relação N:N. Registra quais figurinhas cada usuário possui, quando foi adicionada, se é repetida e em qual quantidade.

| Coluna          | Tipo         | Descrição                               |
|-----------------|--------------|-----------------------------------------|
| `col_id`        | INT PK AUTO  | Identificador único                     |
| `col_data`      | DATE         | Data de adição à coleção               |
| `col_repetida`  | BOOLEAN      | TRUE se o usuário tiver duplicada       |
| `col_qtd`       | INT          | Quantidade dessa figurinha              |
| `id_usuario`    | INT FK       | Referência a `Usuario(usu_id)`          |
| `id_figurinha`  | INT FK       | Referência a `Figurinha(fig_id)`        |

> 📌 `Colecao` é a **entidade associativa** modelada no BRModelo entre `Usuario` e `Figurinha`.

---

#### `Troca`
Registra trocas propostas por um usuário.

| Coluna       | Tipo         | Descrição                                     |
|--------------|--------------|-----------------------------------------------|
| `tro_id`     | INT PK AUTO  | Identificador único                           |
| `tro_data`   | DATE         | Data da troca                                 |
| `tro_status` | VARCHAR(25)  | Status (ex: aberta, concluída, cancelada)     |
| `id_usuario` | INT FK       | Referência a `Usuario(usu_id)`                |

---

#### `Troca_Figurinha`
Tabela de junção N:N entre `Troca` e `Figurinha`. Permite que uma troca envolva múltiplas figurinhas.

| Coluna         | Tipo        | Descrição                           |
|----------------|-------------|-------------------------------------|
| `t_f_id`       | INT PK AUTO | Identificador único                 |
| `id_troca`     | INT FK      | Referência a `Troca(tro_id)`        |
| `id_figurinha` | INT FK      | Referência a `Figurinha(fig_id)`    |

---

### Relacionamentos entre tabelas

```
Usuario      ──< Colecao >──  Figurinha
Figurinha    >──            ──  Jogador
Figurinha    >──            ──  Album
Jogador      >──            ──  Selecao
Usuario      ──<            ──  Troca
Troca        ──< Troca_Figurinha >──  Figurinha
```

---

### Como criar o banco

Execute o script `Copa_expo.sql` no MySQL:

```bash
mysql -u root -p < Copa_expo.sql
```

Ou abra o arquivo no **MySQL Workbench** e execute.

---

## 🔗 Integração Python + MySQL

```
BRModelo (modelo conceitual)
        ↓
MySQL Workbench (modelo lógico/físico)
        ↓
Banco Copa_expo criado via Copa_expo.sql
        ↓
Python conecta via mysql-connector-python
        ↓
cursorcp executa os SELECT com JOINs
        ↓
Menu interativo no terminal
```

---

## 🛠️ Tecnologias Utilizadas

| Tecnologia              | Uso                                                    |
|-------------------------|--------------------------------------------------------|
| Python 3                | Linguagem principal — menu, funções e lógica           |
| MySQL                   | Banco de dados relacional                              |
| MySQL Workbench         | Modelagem lógica e execução do script SQL              |
| BRModelo                | Modelagem conceitual (entidades, losangos, cardinalidades) |
| mysql-connector-python  | Biblioteca de conexão Python ↔ MySQL (`cursorcp`)     |

---

## 👨‍💻 Autor

Desenvolvido por **Gabryel** como projeto acadêmico das disciplinas de **Banco de Dados e Python**.
