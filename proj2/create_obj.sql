
-- 1
DROP TABLE GEOREGIONS_OBJ;
DROP TABLE HEADINGS_OBJ;
DROP TABLE MUNICIPALITIES_OBJ;
DROP TABLE PARTIES_OBJ;
DROP TABLE PERIODS_OBJ;
DROP TABLE LEADERSHIPS_OBJ;

DROP TYPE PeriodType FORCE;
DROP TYPE HeadingType FORCE;
DROP TYPE PartyType FORCE;
DROP TYPE GeoRegionType FORCE;
DROP TYPE FinEntryType FORCE;
DROP TYPE FinEntryTable FORCE;
DROP TYPE MunicipalityType FORCE;
DROP TYPE LeadershipType FORCE;

-- 1. PeriodType
CREATE OR REPLACE TYPE PeriodType AS OBJECT (
  periodId NUMBER,
  year NUMBER,
  quarter NUMBER
);
/

-- 2. HeadingType (hierarchical: parent as REF to HeadingType)
CREATE OR REPLACE TYPE HeadingType AS OBJECT (
  headingId NUMBER,
  description VARCHAR2(100),
  type CHAR(1),
  hlevel NUMBER,
  parent REF HeadingType,

  -- Add member function declaration
  MEMBER FUNCTION is_decendant_or_self (p_headingId NUMBER) RETURN NUMBER
);
/

-- 3. PartyType
CREATE OR REPLACE TYPE PartyType AS OBJECT (
  acronym VARCHAR2(10),
  partyName VARCHAR2(100),
  spectrum VARCHAR2(50)
);
/

-- 4. GeoRegionType (used for municipalities with geo hierarchy)
CREATE OR REPLACE TYPE GeoRegionType AS OBJECT (
  code VARCHAR2(10),
  designation VARCHAR2(100),
  acronym VARCHAR2(10),
  area FLOAT,
  population NUMBER,
  geoLevel VARCHAR2(10),
  parent REF GeoRegionType
);
/

-- 5. FinEntryType for Expenses and Revenues (financial entry)
CREATE OR REPLACE TYPE FinEntryType AS OBJECT (
  amount NUMBER(15,2),
  heading REF HeadingType,
  period REF PeriodType
);
/

-- Nested table of FinEntryType
CREATE OR REPLACE TYPE FinEntryTable AS TABLE OF FinEntryType;
/

-- 6. MunicipalityType
CREATE OR REPLACE TYPE MunicipalityType AS OBJECT (
  code      VARCHAR2(10),
  designation VARCHAR2(100),
  acronym   VARCHAR2(10),
  area      FLOAT,
  population  NUMBER,
  geoLevel  VARCHAR2(10),
  parent    REF GeoRegionType,
  expenses  FinEntryTable,
  revenues  FinEntryTable,

  -- Add member function declaration
  MEMBER FUNCTION expense_per_year (yr NUMBER) RETURN NUMBER,
  MEMBER FUNCTION expense_per_km2_per_year (yr NUMBER) RETURN NUMBER,
  MEMBER FUNCTION expense_per_period(p_periodId NUMBER) RETURN NUMBER,
  MEMBER FUNCTION expense_per_heading (p_headingId NUMBER) RETURN NUMBER,
  MEMBER FUNCTION expense_per_heading_per_period (p_headingId NUMBER, p_periodId NUMBER) RETURN NUMBER,
  MEMBER FUNCTION expense_per_heading_description (p_heading_description VARCHAR2) RETURN NUMBER,
  MEMBER FUNCTION expense_per_heading_description_per_period (p_heading_description VARCHAR2, p_periodId NUMBER) RETURN NUMBER,
  MEMBER FUNCTION revenue_per_heading(p_headingId NUMBER) RETURN NUMBER
);
/

-- 7. LeadershipType
CREATE OR REPLACE TYPE LeadershipType AS OBJECT (
  municipality REF MunicipalityType,
  period REF PeriodType,
  party REF PartyType
);
/

CREATE TABLE Periods_Obj OF PeriodType (
  PRIMARY KEY (periodId)
);

CREATE TABLE Headings_Obj OF HeadingType (
  PRIMARY KEY (headingId),
  SCOPE FOR (parent) IS Headings_Obj
);

CREATE TABLE Parties_Obj OF PartyType (
  PRIMARY KEY (acronym)
);

CREATE TABLE GeoRegions_Obj OF GeoRegionType (
  PRIMARY KEY (code),
  SCOPE FOR (parent) IS GeoRegions_Obj
);

CREATE TABLE Municipalities_Obj OF MunicipalityType (
  PRIMARY KEY (code),
  SCOPE FOR (parent) IS GeoRegions_Obj
)
NESTED TABLE expenses STORE AS ExpenseStore
NESTED TABLE revenues STORE AS RevenueStore;

CREATE TABLE Leaderships_Obj OF LeadershipType (
  SCOPE FOR (municipality) IS Municipalities_Obj,
  SCOPE FOR (period) IS Periods_Obj,
  SCOPE FOR (party) IS Parties_Obj
);

-- Add unique constraint on REF columns (if possible)
CREATE UNIQUE INDEX leadership_unique_idx ON Leaderships_Obj (municipality, period);


-- 2.
-- Periods
INSERT INTO Periods_Obj
SELECT PeriodType(periodId, year, quarter)
FROM Periods;

-- Headings
INSERT INTO Headings_Obj
SELECT HeadingType(
  headingId,
  description,
  type,
  hlevel,
  NULL  -- parent set to NULL initially
)
FROM Headings;

COMMIT;

UPDATE Headings_Obj h
SET parent = (
  SELECT REF(hp)
  FROM Headings_Obj hp
  WHERE hp.headingId = (
  SELECT parent FROM Headings WHERE headingId = h.headingId
  )
)
WHERE EXISTS (
  SELECT 1 FROM Headings sh WHERE sh.headingId = h.headingId AND sh.parent IS NOT NULL
);

COMMIT;

-- Parties
INSERT INTO Parties_Obj
SELECT PartyType(acronym, partyName, spectrum)
FROM Parties;

-- Insert all rows with NULL parents for now
INSERT INTO GeoRegions_Obj
SELECT GeoRegionType(
  code,
  designation,
  acronym,
  area,
  population,
  geoLevel,
  NULL  -- parent set as NULL initially
)
FROM Municipalities m;

COMMIT;

-- Update parent refs with correct references
UPDATE GeoRegions_Obj gr
SET parent = (
  SELECT REF(p)
  FROM GeoRegions_Obj p
  WHERE p.code = (
  SELECT parent FROM Municipalities WHERE code = gr.code
  )
)
WHERE EXISTS (
  SELECT 1 FROM Municipalities m WHERE m.code = gr.code AND m.parent IS NOT NULL
);

COMMIT;

-- Municipalities
INSERT INTO Municipalities_Obj
SELECT MunicipalityType(
  m.code,
  m.designation,
  m.acronym,
  m.area,
  m.population,
  m.geoLevel,
  (SELECT REF(g) FROM GeoRegions_Obj g WHERE g.code = m.parent),
  CAST(
  MULTISET(
    SELECT FinEntryType(
      ae.amount,
      (SELECT REF(h) FROM Headings_Obj h WHERE h.headingId = ae.headingId),
      (SELECT REF(p) FROM Periods_Obj p WHERE p.periodId = ae.periodId)
    )
    FROM AExpenses ae
    WHERE ae.code = m.code
  ) AS FinEntryTable
  ),
  CAST(
  MULTISET(
    SELECT FinEntryType(
      ar.amount,
      (SELECT REF(h) FROM Headings_Obj h WHERE h.headingId = ar.headingId),
      (SELECT REF(p) FROM Periods_Obj p WHERE p.periodId = ar.periodId)
    )
    FROM ARevenues ar
    WHERE ar.code = m.code
  ) AS FinEntryTable
  )
)
FROM Municipalities m;

-- Leaderships
INSERT INTO Leaderships_Obj
SELECT LeadershipType(
  (SELECT REF(m) FROM Municipalities_Obj m WHERE m.code = l.code),
  (SELECT REF(p) FROM Periods_Obj p WHERE p.periodId = l.periodId),
  (SELECT REF(pt) FROM Parties_Obj pt WHERE pt.acronym = l.acronym)
)
FROM Leaderships l;

