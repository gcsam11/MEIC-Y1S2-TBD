DROP TABLE ZParticipacoes;
DROP TABLE ZVotacoes;
DROP TABLE ZListas;
DROP TABLE ZPartidos;
DROP TABLE ZFreguesias;
DROP TABLE ZConcelhos;
DROP TABLE ZDistritos;

CREATE TABLE ZDistritos (
    codigo Number(2) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    regiao VarChar2(1)
);

CREATE TABLE ZConcelhos (
    codigo Number(4) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    distrito Number(2) NOT NULL,
    FOREIGN KEY (distrito) REFERENCES ZDistritos(codigo)
);

CREATE TABLE ZFreguesias (
    codigo Number(6) NOT NULL PRIMARY KEY,
    nome VarChar2(50) NOT NULL,
    concelho Number(4) NOT NULL,
    FOREIGN KEY (concelho) REFERENCES ZConcelhos(codigo)
);

CREATE TABLE ZPartidos (
    sigla VarChar2(10) NOT NULL PRIMARY KEY,
    designacao VarChar2(100),
    lado VarChar2(3),
    parlamentar VarChar2(1)
);

CREATE TABLE ZListas (
    distrito Number(2) NOT NULL,
    partido VarChar2(10) NOT NULL,
    mandatos Number(3),
    CONSTRAINT PK_ZListas PRIMARY KEY (distrito, partido),
    FOREIGN KEY (distrito) REFERENCES ZDistritos(codigo),
    FOREIGN KEY (partido) REFERENCES ZPartidos(sigla)
);

CREATE TABLE ZVotacoes (
    freguesia Number(6) NOT NULL,
    partido VarChar2(10) NOT NULL,
    votos Number(10),
    CONSTRAINT PK_ZVotacoes PRIMARY KEY (freguesia, partido),
    FOREIGN KEY (freguesia) REFERENCES ZFreguesias(codigo),
    FOREIGN KEY (partido) REFERENCES ZPartidos(sigla)

);

CREATE TABLE ZParticipacoes (
    distrito Number(2) NOT NULL PRIMARY KEY,
    incritos Number(10),
    votantes Number(10),
    abstencoes Number(10),
    brancos Number(10),
    nulos Number(10),
    FOREIGN KEY (distrito) REFERENCES ZDistritos(codigo)
);

-- INDICES
CREATE INDEX idx_votacoes_partido_votos ON ZVotacoes (partido, votos);
CREATE INDEX idx_freguesias_codigo_concelho ON ZFreguesias (codigo, concelho);
CREATE INDEX idx_concelhos_codigo_distrito ON ZConcelhos (codigo, distrito);
CREATE INDEX idx_concelhos_codigo_nome ON ZConcelhos (codigo, nome);
CREATE INDEX idx_distritos_codigo_nome ON ZDistritos (codigo, nome);

--CREATE INDEX b_tree_idx_zcon_distrito ON ZConcelhos (distrito);
--CREATE INDEX b_tree_idx_zvot_partido ON ZVotacoes (partido);

--CREATE BITMAP INDEX bitmap_index_partido ON ZVotacoes(partido);
--CREATE BITMAP INDEX bitmap_index_distrito ON ZConcelhos(distrito);

-- Seed Z Tables
INSERT INTO ZDistritos SELECT * FROM Distritos;
INSERT INTO ZConcelhos SELECT * FROM Concelhos;
INSERT INTO ZFreguesias SELECT * FROM Freguesias;
INSERT INTO ZPartidos SELECT * FROM Partidos;
INSERT INTO ZListas SELECT * FROM Listas;
INSERT INTO ZVotacoes SELECT * FROM Votacoes;
INSERT INTO ZParticipacoes SELECT * FROM Participacoes;
