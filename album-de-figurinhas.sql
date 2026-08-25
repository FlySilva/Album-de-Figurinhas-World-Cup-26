CREATE DATABASE album-de-figurinhas;
USE album-de-figurinhas;

CREATE TABLE Usuario(
    usu_id INT PRIMARY KEY AUTO_INCREMENT,
    usu_nome VARCHAR(100) NOT NULL,
    usu_email VARCHAR(150) NOT NULL,
    usu_senha VARCHAR(100) NOT NULL
);

CREATE TABLE Selecao(
    sel_id INT PRIMARY KEY AUTO_INCREMENT,
    sel_pais VARCHAR(50) NOT NULL,
    sel_conf VARCHAR(50) NOT NULL
);

CREATE TABLE Jogador(
    jog_id INT PRIMARY KEY AUTO_INCREMENT,
    jog_nome VARCHAR(100) NOT NULL,
    jog_pos VARCHAR(50) NOT NULL,
    jog_num INT NOT NULL,

    id_selecao INT,

    FOREIGN KEY (id_selecao)
    REFERENCES Selecao(sel_id)
);

CREATE TABLE Album(
    alb_id INT PRIMARY KEY AUTO_INCREMENT,
    alb_nome VARCHAR(50) NOT NULL,
    alb_edicao VARCHAR(50) NOT NULL,
    alb_ano YEAR NOT NULL
);

CREATE TABLE Figurinha(
    fig_id INT PRIMARY KEY AUTO_INCREMENT,
    fig_raridade VARCHAR(50) NOT NULL,

    id_jogador INT,
    id_album INT,

    FOREIGN KEY (id_jogador)
    REFERENCES Jogador(jog_id),

    FOREIGN KEY (id_album)
    REFERENCES Album(alb_id)
);

CREATE TABLE Colecao(
    col_id INT PRIMARY KEY AUTO_INCREMENT,
    col_data DATE NOT NULL,
    col_repetida BOOLEAN NOT NULL,
    col_qtd INT NOT NULL,

    id_usuario INT,
    id_figurinha INT,

    FOREIGN KEY (id_usuario)
    REFERENCES Usuario(usu_id),

    FOREIGN KEY (id_figurinha)
    REFERENCES Figurinha(fig_id)
);

CREATE TABLE Troca(
    tro_id INT PRIMARY KEY AUTO_INCREMENT,
    tro_data DATE NOT NULL,
    tro_status VARCHAR(25) NOT NULL,

    id_usuario INT,

    FOREIGN KEY (id_usuario)
    REFERENCES Usuario(usu_id)
);

CREATE TABLE Troca_Figurinha(
    t_f_id INT PRIMARY KEY AUTO_INCREMENT,

    id_troca INT,
    id_figurinha INT,

    FOREIGN KEY (id_troca)
    REFERENCES Troca(tro_id),

    FOREIGN KEY (id_figurinha)
    REFERENCES Figurinha(fig_id)
);
