# 📒 Álbum de Figurinhas — Copa do Mundo 2026

Projeto acadêmico desenvolvido nas disciplinas de **Banco de Dados e Python**, simulando um sistema digital de álbum de figurinhas da Copa do Mundo FIFA 2026. O sistema permite que usuários cadastrem conta, colecionem figurinhas de jogadores, acompanhem o progresso do álbum e realizem trocas entre si.

---

## 🗂️ Estrutura do Projeto

```
album-de-figurinhas/
├── main.py            # Menu interativo — ponto de entrada do sistema
├── database.py        # Conexão com o banco e criação das tabelas
├── usuario.py         # Cadastro, login e gerenciamento de usuários
├── colecao.py         # Gerenciamento da coleção de figurinhas
├── troca.py           # Sistema de trocas entre usuários
└── dados_iniciais.sql # Script SQL com seleções, jogadores e figurinhas
```

---

## 🐍 Parte 1 — Python

### Como funciona

O programa roda no terminal através do arquivo `main.py`, que apresenta um menu interativo. Todo o acesso ao banco de dados é feito via biblioteca `mysql-connector-python`, e cada arquivo Python cuida de uma responsabilidade diferente do sistema.

### Arquivos e suas funções

#### `database.py` — Conexão e criação das tabelas
Responsável por conectar ao MySQL usando as configurações definidas no dicionário `CONFIG`, e por criar todas as tabelas do banco automaticamente na primeira execução, caso ainda não existam.

```python
CONFIG = {
    "host":     "localhost",
    "user":     "root",
    "password": "sua_senha",  # substitua pela sua senha
    "database": "album-de-figurinhas"
}
```

#### `usuario.py` — Cadastro e autenticação
Gerencia o cadastro de novos usuários e o login. As senhas são armazenadas com criptografia **SHA-256** — nunca em texto puro. Funções disponíveis:

- `cadastrar_usuario(nome, email, senha)` — cadastra um novo usuário
- `login(email, senha)` — verifica credenciais e retorna os dados do usuário
- `buscar_usuario(id_usuario)` — busca um usuário pelo ID
- `listar_usuarios()` — lista todos os usuários cadastrados
- `alterar_senha(id_usuario, senha_nova)` — atualiza a senha
- `excluir_usuario(id_usuario)` — remove um usuário

#### `colecao.py` — Gerenciamento da coleção
Controla todas as operações relacionadas às figurinhas do usuário. Funções disponíveis:

- `adicionar_figurinha(id_usuario, numero)` — adiciona figurinha; se já existir, incrementa a quantidade e marca como **repetida** automaticamente
- `remover_figurinha(id_usuario, numero)` — remove uma figurinha da coleção
- `ver_colecao(id_usuario)` — exibe a coleção completa com JOIN entre figurinha, jogador e seleção
- `figurinhas_faltando(id_usuario)` — retorna figurinhas que o usuário ainda não possui
- `figurinhas_repetidas(id_usuario)` — retorna apenas as figurinhas marcadas como repetidas
- `progresso_album(id_usuario)` — retorna estatísticas: total, tenho, faltando, repetidas e percentual

#### `troca.py` — Sistema de trocas
Gerencia as trocas entre usuários. O motor de matchmaking cruza automaticamente as figurinhas repetidas de um usuário com as que faltam para outro. Funções disponíveis:

- `propor_troca(id_usuario, numero)` — publica uma figurinha repetida para troca
- `buscar_matches(id_usuario)` — encontra usuários com quem vale trocar usando JOIN entre coleções
- `aceitar_troca(id_troca, id_usuario_aceita)` — conclui a troca e atualiza as coleções dos dois lados
- `cancelar_troca(id_troca, id_usuario)` — cancela uma troca aberta
- `listar_trocas_abertas()` — exibe todas as trocas disponíveis na plataforma

#### `main.py` — Menu interativo
Ponto de entrada do sistema. Gerencia a sessão do usuário logado e apresenta os menus navegáveis no terminal:

```
────────────────────────────────────────────────
  Copa 2026 — Álbum de Figurinhas
────────────────────────────────────────────────
  1. Cadastrar conta
  2. Entrar (login)
  0. Sair

  [Após o login]
  1. Ver minha coleção
  2. Adicionar figurinha
  3. Ver figurinhas que faltam
  4. Ver figurinhas repetidas
  5. Estatísticas do álbum
  6. Menu de trocas
```

### Como executar

**1. Instale a dependência:**
```bash
pip install mysql-connector-python
```

**2. Configure sua senha em `database.py`:**
```python
CONFIG = {
    "host":     "localhost",
    "user":     "root",
    "password": "sua_senha",  # troque aqui
    "database": "copa2026"
}
```

**3. Execute o sistema:**
```bash
python main.py
```
As tabelas são criadas automaticamente na primeira execução.

---

## 🗄️ Parte 2 — Banco de Dados (MySQL)

### Modelagem

O banco foi projetado a partir de um **modelo conceitual feito no BRModelo**, seguindo a notação de entidades, losangos de relacionamento e cardinalidades `(min, max)` em ambos os lados. O modelo lógico foi implementado no **MySQL Workbench** e depois integrado ao Python.

### Tabelas

#### `selecao`
Armazena as seleções participantes da Copa 2026.

| Coluna        | Tipo        | Descrição              |
|---------------|-------------|------------------------|
| id_selecao    | INT (PK)    | Identificador único    |
| pais          | VARCHAR(60) | Nome do país           |
| confederacao  | VARCHAR(10) | Ex: CONMEBOL, UEFA     |

#### `jogador`
Armazena os jogadores vinculados às suas seleções.

| Coluna     | Tipo         | Descrição                        |
|------------|--------------|----------------------------------|
| id_jogador | INT (PK)     | Identificador único              |
| nome       | VARCHAR(100) | Nome do jogador                  |
| posicao    | VARCHAR(20)  | Ex: ATA, MEI, ZAG, GOL          |
| id_selecao | INT (FK)     | Referência à tabela `selecao`    |

#### `album`
Dados do álbum da edição da Copa.

| Coluna   | Tipo         | Descrição          |
|----------|--------------|--------------------|
| id_album | INT (PK)     | Identificador único|
| nome     | VARCHAR(100) | Nome do álbum      |
| edicao   | VARCHAR(20)  | Ex: 2026           |
| ano      | INT          | Ano da edição      |

#### `figurinha`
Cada figurinha do álbum. O `numero` é a chave primária, pois é único dentro da Copa 2026.

| Coluna     | Tipo     | Descrição                         |
|------------|----------|-----------------------------------|
| numero     | INT (PK) | Número da figurinha no álbum      |
| raridade   | INT      | Escala de 1 a 5                   |
| id_jogador | INT (FK) | Referência à tabela `jogador`     |
| id_album   | INT (FK) | Referência à tabela `album`       |

#### `usuario`
Usuários cadastrados no sistema.

| Coluna     | Tipo         | Descrição                        |
|------------|--------------|----------------------------------|
| id_usuario | INT (PK)     | Identificador único              |
| nome       | VARCHAR(100) | Nome do usuário                  |
| email      | VARCHAR(150) | E-mail único                     |
| senha_hash | VARCHAR(255) | Senha criptografada com SHA-256  |
| criado_em  | DATETIME     | Data de cadastro                 |

#### `colecao` — Entidade Associativa
Registra quais figurinhas cada usuário possui. Por ser uma relação N:N entre `usuario` e `figurinha`, ela é uma **entidade associativa** com chave primária composta.

| Coluna     | Tipo     | Descrição                                  |
|------------|----------|--------------------------------------------|
| id_usuario | INT (FK) | Referência à tabela `usuario`              |
| numero     | INT (FK) | Referência à tabela `figurinha`            |
| qtd        | INT      | Quantidade dessa figurinha que o usuário tem |
| repetida   | BOOLEAN  | TRUE se o usuário tiver mais de uma        |
| data_add   | DATETIME | Data em que foi adicionada                 |

> 🔑 **Chave primária composta:** `(id_usuario, numero)`

#### `troca`
Registro das trocas propostas entre usuários.

| Coluna     | Tipo        | Descrição                                      |
|------------|-------------|------------------------------------------------|
| id_troca   | INT (PK)    | Identificador único                            |
| id_usuario | INT (FK)    | Usuário que propôs a troca                     |
| numero     | INT (FK)    | Figurinha oferecida                            |
| status     | VARCHAR(20) | `aberta`, `concluida` ou `cancelada`           |
| criada_em  | DATETIME    | Data da proposta                               |

### Relacionamentos

```
usuario   ──(1,1)── colecao ──(0,N)── figurinha
figurinha ──(N,1)── pertence ──(1,1)── album
figurinha ──(1,1)── representa ──(1,N)── jogador
jogador   ──(N,1)── integra ──(1,1)── selecao
usuario   ──(1,1)── propõe ──(0,N)── troca
troca     ──(1,1)── envolve ──(0,N)── figurinha
```

### Dados iniciais — `dados_iniciais.sql`

O arquivo popula o banco com os dados da Copa 2026:

- **1** álbum
- **10** seleções (Brasil, Argentina, França, Inglaterra, Alemanha, Espanha, Portugal, Noruega, Egito, Bélgica)
- **19** jogadores (Vinicius Jr., Messi, Mbappé, Haaland, Cristiano Ronaldo, entre outros)
- **19** figurinhas com raridade de 4 a 5 estrelas

Para popular o banco:
```bash
mysql -u root -p album-de-figurinhas < dados_iniciais.sql
```

---

## 🔗 Integração Python + MySQL

```
BRModelo Conceitual
        ↓
  MySQL Workbench (modelo lógico + físico)
        ↓
  Tabelas criadas via database.py
        ↓
  Python acessa via mysql-connector-python
        ↓
  CRUD em usuario / colecao / troca
        ↓
  Menu interativo no terminal (main.py)
```

---

## 🛠️ Tecnologias Utilizadas

| Tecnologia              | Uso                                      |
|-------------------------|------------------------------------------|
| Python 3                | Linguagem principal da aplicação         |
| MySQL                   | Banco de dados relacional                |
| MySQL Workbench         | Modelagem lógica e administração do banco|
| BRModelo                | Modelagem conceitual (entidades e relacionamentos) |
| mysql-connector-python  | Biblioteca de conexão Python ↔ MySQL    |
| SHA-256                 | Criptografia das senhas dos usuários     |

---

## 👨‍💻 Autor

Desenvolvido por **Gabryel Oliveira** como projeto acadêmico das disciplinas de **Banco de Dados e Python**.
