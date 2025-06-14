
BEGIN
  BEGIN
  EXECUTE IMMEDIATE 'DROP TABLE Periods CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE Headings CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE Parties CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE Municipalities CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE Leaderships CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE AExpenses CASCADE CONSTRAINTS';
  EXECUTE IMMEDIATE 'DROP TABLE ARevenues CASCADE CONSTRAINTS';
  EXCEPTION
  WHEN OTHERS THEN
    IF SQLCODE != -942 THEN
      RAISE;
    END IF;
  END;
END;
/

-- 1. Periods
CREATE TABLE Periods (
  periodId   NUMBER PRIMARY KEY,
  year    NUMBER,
  quarter NUMBER
);

-- 2. Headings (hierarchical)
CREATE TABLE Headings (
  headingId  NUMBER PRIMARY KEY,
  description VARCHAR2(100),
  type      CHAR(1), -- 'D', 'R', etc.
  hlevel    NUMBER,
  parent    NUMBER,
  FOREIGN KEY (parent) REFERENCES Headings(headingId)
);

-- 3. Parties
CREATE TABLE Parties (
  acronym  VARCHAR2(10) PRIMARY KEY,
  partyName  VARCHAR2(100),
  spectrum   VARCHAR2(50)
);

-- 4. Municipalities (geographical hierarchy + attributes)
CREATE TABLE Municipalities (
  code      VARCHAR2(10) PRIMARY KEY,
  designation VARCHAR2(100),
  acronym   VARCHAR2(10),
  area      FLOAT,
  population  NUMBER,
  geoLevel  VARCHAR2(10),
  parent    VARCHAR2(10),
  FOREIGN KEY (parent) REFERENCES Municipalities(code)
);

-- 5. Leaderships
CREATE TABLE Leaderships (
  code     VARCHAR2(10),
  periodId   NUMBER,
  acronym  VARCHAR2(10),
  PRIMARY KEY (code, periodId),
  FOREIGN KEY (code) REFERENCES Municipalities(code),
  FOREIGN KEY (periodId) REFERENCES Periods(periodId),
  FOREIGN KEY (acronym) REFERENCES Parties(acronym)
);

-- 6. Annual Expenses
CREATE TABLE AExpenses (
  aexpenseId  NUMBER PRIMARY KEY,
  headingId   NUMBER,
  periodId  NUMBER,
  code      VARCHAR2(10),
  amount    NUMBER(15,2),
  FOREIGN KEY (headingId) REFERENCES Headings(headingId),
  FOREIGN KEY (periodId) REFERENCES Periods(periodId),
  FOREIGN KEY (code) REFERENCES Municipalities(code)
);

-- 7. Annual Revenues
CREATE TABLE ARevenues (
  arevenueId  NUMBER PRIMARY KEY,
  headingId   NUMBER,
  periodId  NUMBER,
  code      VARCHAR2(10),
  amount    NUMBER(15,2),
  FOREIGN KEY (headingId) REFERENCES Headings(headingId),
  FOREIGN KEY (periodId) REFERENCES Periods(periodId),
  FOREIGN KEY (code) REFERENCES Municipalities(code)
);

-- Periods: 2020–2022, Quarters 1–4
INSERT INTO Periods VALUES (1, 2020, 1);
INSERT INTO Periods VALUES (2, 2020, 2);
INSERT INTO Periods VALUES (3, 2020, 3);
INSERT INTO Periods VALUES (4, 2020, 4);

INSERT INTO Periods VALUES (5, 2021, 1);
INSERT INTO Periods VALUES (6, 2021, 2);
INSERT INTO Periods VALUES (7, 2021, 3);
INSERT INTO Periods VALUES (8, 2021, 4);

INSERT INTO Periods VALUES (9, 2022, 1);
INSERT INTO Periods VALUES (10, 2022, 2);
INSERT INTO Periods VALUES (11, 2022, 3);
INSERT INTO Periods VALUES (12, 2022, 4);

-- Headings: Expense and Revenue categories
INSERT INTO Headings VALUES (1, 'Total Expenses', 'D', 1, NULL);
INSERT INTO Headings VALUES (2, 'Salaries', 'D', 2, 1);
INSERT INTO Headings VALUES (3, 'Investments', 'D', 2, 1);
INSERT INTO Headings VALUES (4, 'Education', 'D', 2, 1);
INSERT INTO Headings VALUES (5, 'Health', 'D', 2, 1);

INSERT INTO Headings VALUES (6, 'Total Revenues', 'R', 1, NULL);
INSERT INTO Headings VALUES (7, 'Taxes', 'R', 2, 6);
INSERT INTO Headings VALUES (8, 'Transfers from State', 'R', 2, 6);

-- Political Parties
INSERT INTO Parties VALUES ('PS', 'Partido Socialista', 'Center-Left');
INSERT INTO Parties VALUES ('PSD', 'Partido Social Democrata', 'Center-Right');
INSERT INTO Parties VALUES ('CDS', 'CDS-PP', 'Right');
INSERT INTO Parties VALUES ('BE', 'Bloco de Esquerda', 'Left');

-- Geo-level regions and municipalities (stored in same table)
-- Geo Levels
INSERT INTO Municipalities VALUES ('PT', 'Portugal', NULL, 92212.0, 10000000, 'Country', NULL);
INSERT INTO Municipalities VALUES ('PT1', 'Continental Portugal', NULL, 89000.0, 9500000, 'NUTI', 'PT');
INSERT INTO Municipalities VALUES ('PT11', 'Norte', NULL, 21278.0, 3500000, 'NUTII', 'PT1');
INSERT INTO Municipalities VALUES ('PT112', 'Porto Metropolitan Area', NULL, 2395.0, 1800000, 'NUTIII', 'PT11');

-- Actual municipalities (geoLevel = NULL)
INSERT INTO Municipalities VALUES ('M1', 'Porto', 'PRT', 41.42, 215000, NULL, 'PT112');
INSERT INTO Municipalities VALUES ('M2', 'Matosinhos', 'MTS', 62.42, 170000, NULL, 'PT112');
INSERT INTO Municipalities VALUES ('M3', 'Vila Nova de Gaia', 'VNG', 168.46, 300000, NULL, 'PT112');

-- Leaderships across periods (each year uses periodId 1, 5, 9 = Q1)
INSERT INTO Leaderships VALUES ('M1', 1, 'PS');
INSERT INTO Leaderships VALUES ('M1', 5, 'PS');
INSERT INTO Leaderships VALUES ('M1', 9, 'PS');

INSERT INTO Leaderships VALUES ('M2', 1, 'PSD');
INSERT INTO Leaderships VALUES ('M2', 5, 'PS');
INSERT INTO Leaderships VALUES ('M2', 9, 'PSD');

INSERT INTO Leaderships VALUES ('M3', 1, 'CDS');
INSERT INTO Leaderships VALUES ('M3', 5, 'CDS');
INSERT INTO Leaderships VALUES ('M3', 9, 'BE');

-- AExpenses: Quarterly spending for Porto (M1), Matosinhos (M2), Gaia (M3)
-- Porto
INSERT INTO AExpenses VALUES (1, 2, 1, 'M1', 3000000);  -- Salaries Q1 2020
INSERT INTO AExpenses VALUES (2, 4, 1, 'M1', 1500000);  -- Education
INSERT INTO AExpenses VALUES (3, 3, 1, 'M1', 2000000);  -- Investments
INSERT INTO AExpenses VALUES (4, 2, 5, 'M1', 3200000);  -- Salaries Q1 2021
INSERT INTO AExpenses VALUES (5, 5, 5, 'M1', 1000000);  -- Health
INSERT INTO AExpenses VALUES (6, 3, 5, 'M1', 2500000);  -- Investments

-- Matosinhos
INSERT INTO AExpenses VALUES (7, 2, 1, 'M2', 2000000);
INSERT INTO AExpenses VALUES (8, 4, 1, 'M2', 1200000);
INSERT INTO AExpenses VALUES (9, 5, 5, 'M2', 800000);
INSERT INTO AExpenses VALUES (10, 3, 5, 'M2', 1700000);

-- Gaia
INSERT INTO AExpenses VALUES (11, 2, 1, 'M3', 4000000);
INSERT INTO AExpenses VALUES (12, 3, 1, 'M3', 3000000);
INSERT INTO AExpenses VALUES (13, 5, 5, 'M3', 2000000);
INSERT INTO AExpenses VALUES (14, 3, 5, 'M3', 2200000);

-- ARevenues: Mix of taxes and transfers
-- Porto
INSERT INTO ARevenues VALUES (1, 7, 1, 'M1', 6000000); -- Taxes Q1 2020
INSERT INTO ARevenues VALUES (2, 8, 1, 'M1', 4000000); -- Transfers
INSERT INTO ARevenues VALUES (3, 7, 5, 'M1', 6200000); -- Taxes Q1 2021
INSERT INTO ARevenues VALUES (4, 8, 5, 'M1', 4300000);

-- Matosinhos
INSERT INTO ARevenues VALUES (5, 7, 1, 'M2', 5000000);
INSERT INTO ARevenues VALUES (6, 8, 1, 'M2', 3500000);
INSERT INTO ARevenues VALUES (7, 7, 5, 'M2', 5400000);
INSERT INTO ARevenues VALUES (8, 8, 5, 'M2', 3800000);

-- Gaia
INSERT INTO ARevenues VALUES (9, 7, 1, 'M3', 7000000);
INSERT INTO ARevenues VALUES (10, 8, 1, 'M3', 6000000);
INSERT INTO ARevenues VALUES (11, 7, 5, 'M3', 7200000);
INSERT INTO ARevenues VALUES (12, 8, 5, 'M3', 6300000);

/*
Object-Relational Design Explanation
In this project, we designed an object-relational (OR) schema to model municipal budget data using the SQL:1999 (SQL3) standard. The schema exploits key object-relational features such as user-defined types (UDTs), nested tables, and object references (REFs), offering a more expressive and modular representation than traditional relational models.
Municipality as a Core Object
We modeled each municipality as an object (MunicipalityType) containing not only scalar attributes like name, area, and population, but also two nested collections: annual expenses (AExpenses) and annual revenues (ARevenues). These nested tables group financial records directly within the context of the municipality they belong to, reflecting the natural ownership of budget data.
Each entry in AExpenses and ARevenues is itself an object containing the amount, and a reference to the heading (e.g., “Education”, “Salaries”) and period (e.g., year 2022). These references ensure data consistency and avoid redundancy across municipalities.
This structure allows queries to be written more intuitively — for instance, retrieving all expenses of a municipality requires no joins and reflects the hierarchical relationship between data elements.
Leadership as a Separate Object
We designed Leadership as a separate object type (LeadershipType) because it represents a relationship across three distinct entities:
A municipality


A political party


A period (e.g., year)
Rather than embedding this information inside the municipality, we modeled leadership as an object with references to the municipality and period, and a direct embedding of the party name. This choice keeps the model flexible and allows political parties to be grouped or aggregated easily in queries, while avoiding unnecessary object complexity when only the party name is needed for analysis.
Referenced and Shared Data
Entities such as Heading (for budget categories), Period (for years), and GeoRegion (for territorial hierarchy) are modeled as independent object tables. They are shared across municipalities and financial records, and are referenced via REF types. This preserves normalization, supports hierarchy traversal (e.g., heading parent-child structure), and avoids duplication.
Design Rationale
Encapsulation: Expenses and revenues are conceptually part of a municipality, so nesting makes logical and query-level sense.


Modularity: Leadership is a separate concern, allowing tracking and aggregation of party performance over time and geography.


Reuse: Headings, periods, and geographical units are reused across many records, modeling them as shared objects avoids redundancy.


Object features: SQL3 extensions (e.g., REF, NESTED TABLE, METHOD) provide a richer, more maintainable and semantically aligned data model than flat relational schemas.
*/
