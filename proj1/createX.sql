DROP TABLE XParticipacoes;
DROP TABLE XVotacoes;
DROP TABLE XListas;
DROP TABLE XPartidos;
DROP TABLE XFreguesias;
DROP TABLE XConcelhos;
DROP TABLE XDistritos;

CREATE TABLE XDistritos (
    codigo Number(2) NOT NULL,
    nome VarChar2(50) NOT NULL,
    regiao VarChar2(1)
);

CREATE TABLE XConcelhos (
    codigo Number(4) NOT NULL,
    nome VarChar2(50) NOT NULL,
    distrito Number(2) NOT NULL
);

CREATE TABLE XFreguesias (
    codigo Number(6) NOT NULL,
    nome VarChar2(50) NOT NULL,
    concelho Number(4) NOT NULL
);

CREATE TABLE XPartidos (
    sigla VarChar2(10) NOT NULL,
    designacao VarChar2(100),
    lado VarChar2(3),
    parlamentar VarChar2(1)
);

CREATE TABLE XListas (
    distrito Number(2) NOT NULL,
    partido VarChar2(10) NOT NULL,
    mandatos Number(3)
);

CREATE TABLE XVotacoes (
    freguesia Number(6) NOT NULL,
    partido VarChar2(10) NOT NULL,
    votos Number(10)
);

CREATE TABLE XParticipacoes (
    distrito Number(2) NOT NULL,
    incritos Number(10),
    votantes Number(10),
    abstencoes Number(10),
    brancos Number(10),
    nulos Number(10)
);

-- Seed Tables
INSERT INTO XDistritos SELECT * FROM Distritos;
INSERT INTO XConcelhos SELECT * FROM Concelhos;
INSERT INTO XFreguesias SELECT * FROM Freguesias;
INSERT INTO XPartidos SELECT * FROM Partidos;
INSERT INTO XListas SELECT * FROM Listas;
INSERT INTO XVotacoes SELECT * FROM Votacoes;
INSERT INTO XParticipacoes SELECT * FROM Participacoes;
