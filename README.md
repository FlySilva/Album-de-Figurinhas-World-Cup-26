# 📒 Álbum de Figurinhas — Copa do Mundo 2026

Projeto desenvolvido em **Python** como trabalho acadêmico, simulando um sistema de álbum de figurinhas digital da Copa do Mundo FIFA 2026. O sistema permite que usuários colecionem figurinhas de jogadores, acompanhem o progresso do álbum e realizem trocas entre si.

> 🔧 Fase atual: aplicação em Python com banco de dados MySQL.  
> 🔜 Próxima etapa: integração com MySQL Workbench.

---

## 🗂️ Estrutura do Projeto

```
copa2026/
├── main.py            # Menu interativo — ponto de entrada do sistema
├── database.py        # Conexão com o banco e criação das tabelas
├── usuario.py         # Cadastro, login e gerenciamento de usuários
├── colecao.py         # Gerenciamento da coleção de figurinhas
├── troca.py           # Sistema de trocas entre usuários
└── dados_iniciais.sql # Script SQL com jogadores e figurinhas da Copa 2026
```

---

## ⚙️ Funcionalidades

### 👤 Usuários
- Cadastro de conta com nome, e-mail e senha
- Login com autenticação por senha criptografada (SHA-256)
- Sessão de usuário durante o uso do sistema

### 📖 Coleção
- Adicionar figurinha pelo número
- Detecção automática de figurinhas repetidas ao adicionar a mesma mais de uma vez
- Visualizar coleção completa com nome do jogador, posição, seleção e raridade
- Ver quais figurinhas ainda faltam no álbum
- Ver figurinhas repetidas disponíveis para troca
- Estatísticas de progresso (total, tenho, faltando, repetidas, percentual)

### 🔄 Trocas
- Propor troca de figurinha repetida
- Motor de matchmaking: encontra automaticamente usuários que têm o que você precisa e precisam do que você tem
- Aceitar troca (atualiza a coleção dos dois lados automaticamente)
- Listar todas as trocas abertas na plataforma

---

## 🗃️ Estrutura do Banco de Dados

O banco foi modelado a partir de um **modelo conceitual no BRModelo**, com as seguintes tabelas:

| Tabela       | Descrição                                              |
|--------------|--------------------------------------------------------|
| `usuario`    | Dados dos usuários cadastrados                         |
| `figurinha`  | Figurinhas do álbum com número, raridade e jogador     |
| `jogador`    | Dados dos jogadores (nome, posição, seleção)           |
| `selecao`    | Seleções participantes da Copa 2026                    |
| `album`      | Dados do álbum (edição, ano)                           |
| `colecao`    | Entidade associativa — registra quais figurinhas cada usuário possui, quantidade e se está repetida |
| `troca`      | Registro das trocas propostas e seus status            |

---

## 🐍 Tecnologias Utilizadas

- **Python 3** — linguagem principal
- **mysql-connector-python** — biblioteca de conexão com o MySQL
- **MySQL** — banco de dados relacional
- **SHA-256** — criptografia de senhas

---

## ▶️ Como Executar

### 1. Instale a dependência
```bash
pip install mysql-connector-python
```

### 2. Crie o banco no MySQL
```sql
CREATE DATABASE copa2026 CHARACTER SET utf8mb4;
```

### 3. Configure a conexão em `database.py`
```python
CONFIG = {
    "host":     "localhost",
    "user":     "root",
    "password": "sua_senha",  # substitua pela sua senha
    "database": "copa2026"
}
```

### 4. Execute o sistema
```bash
python main.py
```
Na primeira execução, as tabelas são criadas automaticamente.

### 5. Popule o banco com dados iniciais (opcional)
```bash
mysql -u root -p copa2026 < dados_iniciais.sql
```
Isso insere as seleções, jogadores e figurinhas da Copa 2026 no banco.

---

## 🖥️ Menu do Sistema

```
────────────────────────────────────────────────
  Copa 2026 — Álbum de Figurinhas
────────────────────────────────────────────────
  1. Cadastrar conta
  2. Entrar (login)
  0. Sair

  Após o login:
  1. Ver minha coleção
  2. Adicionar figurinha
  3. Ver figurinhas que faltam
  4. Ver figurinhas repetidas
  5. Estatísticas do álbum
  6. Menu de trocas
```

---

## 🔜 Próximas Etapas

- Integração e modelagem visual no **MySQL Workbench**
- Diagrama ER gerado pelo Workbench
- Interface web conectada ao backend Python

---

## 👨‍💻 Autor

Desenvolvido por **Gabryel Oliveira** como projeto acadêmico da disciplina de Banco de Dados e Python.
