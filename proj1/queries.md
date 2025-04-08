# Queries
## 1. Seleção e junção
### a. Quais os códigos e nomes de freguesias do concelho 1103? E do concelho “Azambuja”?
```sql
SELECT codigo, nome FROM $Freguesias WHERE concelho = 1103;
```
```sql
SELECT f.codigo, f.nome FROM $Freguesias f
    INNER JOIN $Concelhos c ON f.concelho = c.codigo 
    WHERE c.nome = 'Azambuja';
```

### b. Indique as siglas e designações dos partidos e o respetivo número de mandatos obtidos no distrito de Lisboa.
```sql
SELECT sigla, designacao, mandatos FROM $Partidos
    INNER JOIN $Listas ON partido = sigla
    INNER JOIN $Distritos ON codigo = distrito
    WHERE nome = 'Lisboa';
```

### c. Indique o número de votos obtido pelo BE nas freguesias do distrito de Lisboa.
```sql
SELECT sum(v.votos) AS votos FROM $Distritos d
    INNER JOIN $Concelhos c ON d.codigo = c.distrito
    INNER JOIN $Freguesias f ON c.codigo = f.concelho
    INNER JOIN $Votacoes v ON f.codigo = v.freguesia
    WHERE d.nome = 'Lisboa' AND v.partido = 'BE';
```

## 2. Agregação 
### a. Quantos votos teve o ‘PS’ a nível nacional?
```sql
SELECT sum(votos) AS votos, partido FROM $Votacoes
    WHERE partido = 'PS' GROUP BY partido;
```
### b. Quantos votos teve cada partido, em cada distrito?
```sql
SELECT sum(votos) AS votos, v.partido, c.distrito
    FROM $Votacoes v
    INNER JOIN $Freguesias f ON v.freguesia = f.codigo
    INNER JOIN $Concelhos c ON f.concelho = c.codigo
    INNER JOIN $Listas l ON l.distrito = c.distrito
    GROUP BY v.partido, c.distrito
    ORDER BY v.partido, c.distrito;
```
### c. Qual o partido que, ao nível de freguesia, registou o maior número de votos? Indique a sigla do partido, o nome da freguesia e os votos correspondentes.
```sql
SELECT nome, partido, votos FROM $Votacoes
    INNER JOIN $Freguesias ON freguesia = codigo
    WHERE votos = (SELECT max(votos) from $Votacoes);
```
### d. Para cada distrito indique qual o seu nome e a designação e número de votos do partido que nele teve melhor votação.
```sql
CREATE VIEW $Votos_Distrito AS
    SELECT sum(votos) AS votos, v.partido, c.distrito
    FROM $Votacoes v
    INNER JOIN $Freguesias f ON v.freguesia = f.codigo
    INNER JOIN $Concelhos c ON f.concelho = c.codigo
    INNER JOIN $Listas l ON l.distrito = c.distrito
    GROUP BY v.partido, c.distrito;

SELECT votos, designacao, nome FROM $Votos_Distrito vd
    INNER JOIN (
        SELECT max(votos) AS votosD, distrito AS codeD
        FROM $Votos_Distrito GROUP BY distrito)
    ON vd.votos = votosD AND vd.distrito = codeD
    INNER JOIN $Partidos ON partido = sigla
    INNER JOIN $Distritos d ON d.codigo = codeD;
```

## 3. Negação.
### Analise de igual forma a questão “Quais os partidos que não concorreram no distrito de Lisboa.”
```sql
SELECT sigla FROM $Partidos
    WHERE sigla NOT IN (
        SELECT partido FROM $Votos_Distrito vd
        INNER JOIN $Distritos d ON vd.distrito = d.codigo
        WHERE nome = 'Lisboa');	
```

## 4.
### A pergunta “Houve algum partido a vencer em todos as freguesias de um concelho do distrito do Porto? Indique código do concelho e sigla do partido.” é de natureza universal. Compare do ponto de vista temporal e de plano de execução as estratégias da dupla negação e da contagem em três situações diferentes (só no contexto Z):

### a. Sem vista para calcular o vencedor em cada freguesia.

#### Dupla Negação
```sql
SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT f.concelho, v.partido FROM ZFreguesias f INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
        ON f.codigo = v.freguesia
        WHERE NOT EXISTS (
            SELECT * FROM ZFreguesias fr INNER JOIN (
                SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
                    SELECT freguesia, max(votos) AS votos
                    FROM ZVotacoes GROUP BY freguesia) b
                ON a.freguesia = b.freguesia AND a.votos = b.votos
                WHERE a.partido <> v.partido) vt
            ON fr.codigo = vt.freguesia
            WHERE f.concelho = fr.concelho)
        GROUP BY f.concelho, v.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

#### Contagem
```sql
SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT f.concelho, v.partido FROM ZFreguesias f INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
        ON f.codigo = v.freguesia
        WHERE EXISTS ( SELECT * FROM
            (SELECT count(*) AS total FROM ZFreguesias b WHERE f.concelho = b.concelho)
            INNER JOIN (
                SELECT count(*) AS fregs FROM ZFreguesias fr INNER JOIN (
                    SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
                        SELECT freguesia, max(votos) AS votos
                        FROM ZVotacoes GROUP BY freguesia) b
                    ON a.freguesia = b.freguesia AND a.votos = b.votos
                    WHERE a.partido = v.partido) vt
                ON fr.codigo = vt.freguesia
                WHERE f.concelho = fr.concelho)
            ON total = fregs)
        GROUP BY f.concelho, v.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

### b. Com vista.

#### Dupla Negação
```sql
DROP VIEW VencedorFreguesia;
CREATE VIEW VencedorFreguesia AS
    SELECT f.concelho, v.freguesia, v.partido FROM ZFreguesias f
        INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
    ON f.codigo = v.freguesia;

SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT concelho, partido FROM VencedorFreguesia a
        WHERE NOT EXISTS (
            SELECT * FROM VencedorFreguesia b
            WHERE a.concelho = b.concelho AND a.partido <> b.partido)
        GROUP BY a.concelho, a.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

#### Contagem
```sql
DROP VIEW VencedorFreguesia;
CREATE VIEW VencedorFreguesia AS
    SELECT f.concelho, v.freguesia, v.partido FROM ZFreguesias f
        INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
    ON f.codigo = v.freguesia;

SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT concelho, partido FROM VencedorFreguesia a
        WHERE EXISTS ( SELECT * FROM
            (SELECT count(*) AS total FROM ZFreguesias b WHERE a.concelho = b.concelho)
            INNER JOIN (SELECT count(*) AS fregs FROM VencedorFreguesia b
                WHERE a.concelho = b.concelho AND a.partido = b.partido)
            ON total = fregs)
        GROUP BY a.concelho, a.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

### c. Com vista materializada (eventualmente com índices).

#### Dupla Negação
```sql
DROP MATERIALIZED VIEW VencedorFreguesiaMat;
CREATE MATERIALIZED VIEW VencedorFreguesiaMat AS
    SELECT f.concelho, v.freguesia, v.partido FROM ZFreguesias f
        INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
    ON f.codigo = v.freguesia;

SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT concelho, partido FROM VencedorFreguesiaMat a
        WHERE NOT EXISTS (
            SELECT * FROM VencedorFreguesiaMat b
            WHERE a.concelho = b.concelho AND a.partido <> b.partido)
        GROUP BY a.concelho, a.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

#### Contagem
```sql
DROP MATERIALIZED VIEW VencedorFreguesiaMat;
CREATE MATERIALIZED VIEW VencedorFreguesiaMat AS
    SELECT f.concelho, v.freguesia, v.partido FROM ZFreguesias f
        INNER JOIN (
        SELECT a.freguesia, a.partido FROM ZVotacoes a INNER JOIN (
            SELECT freguesia, max(votos) AS votos
            FROM ZVotacoes GROUP BY freguesia) b
        ON a.freguesia = b.freguesia AND a.votos = b.votos) v
    ON f.codigo = v.freguesia;

SELECT concelho, partido FROM ZDistritos d
    INNER JOIN ZConcelhos c ON d.codigo = c.distrito INNER JOIN (
    SELECT concelho, partido FROM VencedorFreguesiaMat a
        WHERE EXISTS ( SELECT * FROM
            (SELECT count(*) AS total FROM ZFreguesias b WHERE a.concelho = b.concelho)
            INNER JOIN (SELECT count(*) AS fregs FROM VencedorFreguesiaMat b
                WHERE a.concelho = b.concelho AND a.partido = b.partido)
            ON total = fregs)
        GROUP BY a.concelho, a.partido)
    ON c.codigo = concelho
    WHERE d.nome = 'Porto';
```

## 5.
### Compare os planos de execução da pesquisa “Quantos votos tiveram o PS e o PSD nos distritos 11, 15 e 17”, considerando no contexto Z
### a. Com índices árvore-B em zconcelhos.distrito e zvotacoes.partido.
```sql
CREATE INDEX b_tree_idx_zcon_distrito ON ZConcelhos (distrito);
CREATE INDEX b_tree_idx_zvot_partido ON ZVotacoes (partido);
-- B-Tree indexes are created by default.

SELECT sum(votos), partido FROM ZVotacoes v
    INNER JOIN ZFreguesias f ON v.freguesia = f.codigo 
    INNER JOIN ZConcelhos c ON c.codigo = f.concelho
    WHERE partido IN ('PS', 'PPDPSD')
    AND distrito IN (11, 15, 17)
    GROUP BY partido;
```
### b. Com índices bitmap.
```sql
CREATE BITMAP INDEX bitmap_index_partido ON ZVotacoes(partido);
CREATE BITMAP INDEX bitmap_index_distrito ON ZConcelhos(distrito);

SELECT sum(votos), partido FROM ZVotacoes v
    INNER JOIN ZFreguesias f ON v.freguesia = f.codigo 
    INNER JOIN ZConcelhos c ON c.codigo = f.concelho
    WHERE partido IN ('PS', 'PPDPSD')
    AND distrito IN (11, 15, 17)
    GROUP BY partido;
```
