DROP TABLE YParticipacoes;
DROP TABLE YVotacoes;
DROP TABLE YListas;
DROP TABLE YPartidos;
DROP TABLE YFreguesias;
DROP TABLE YConcelhos;
DROP TABLE YDistritos;

CREATE TABLE YDistritos (
    codigo Number(2) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    regiao VarChar2(1)
);

CREATE TABLE YConcelhos (
    codigo Number(4) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    distrito Number(2) NOT NULL,
    FOREIGN KEY (distrito) REFERENCES YDistritos(codigo)
);

CREATE TABLE YFreguesias (
    codigo Number(6) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    concelho Number(4) NOT NULL,
    FOREIGN KEY (concelho) REFERENCES YConcelhos(codigo)
);

CREATE TABLE YPartidos (
    sigla VarChar2(10) NOT NULL PRIMARY KEY,
    designacao VarChar2(100),
    lado VarChar2(3),
    parlamentar VarChar2(1)
);

CREATE TABLE YListas (
    distrito Number(2) NOT NULL,
    partido VarChar2(10) NOT NULL,
    mandatos Number(3),
    CONSTRAINT PK_YListas PRIMARY KEY (distrito, partido),
    FOREIGN KEY (distrito) REFERENCES YDistritos(codigo),
    FOREIGN KEY (partido) REFERENCES YPartidos(sigla)
);

CREATE TABLE YVotacoes (
    freguesia Number(6) NOT NULL,
    partido VarChar2(10) NOT NULL,
    votos Number(10),
    CONSTRAINT PK_YVotacoes PRIMARY KEY (freguesia, partido),
    FOREIGN KEY (freguesia) REFERENCES YFreguesias(codigo),
    FOREIGN KEY (partido) REFERENCES YPartidos(sigla)

);

CREATE TABLE YParticipacoes (
    distrito Number(2) NOT NULL PRIMARY KEY,
    incritos Number(10),
    votantes Number(10),
    abstencoes Number(10),
    brancos Number(10),
    nulos Number(10),
    FOREIGN KEY (distrito) REFERENCES YDistritos(codigo)
);

-- Seed Y Tables
INSERT INTO YDistritos SELECT * FROM Distritos;
INSERT INTO YConcelhos SELECT * FROM Concelhos;
INSERT INTO YFreguesias SELECT * FROM Freguesias;
INSERT INTO YPartidos SELECT * FROM Partidos;
INSERT INTO YListas SELECT * FROM Listas;
INSERT INTO YVotacoes SELECT * FROM Votacoes;
INSERT INTO YParticipacoes SELECT * FROM Participacoes;
