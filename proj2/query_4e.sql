
-- 4.e
CREATE OR REPLACE VIEW SalariesPerThousandInhabitants AS SELECT
  l.period.year AS "Year",
  p.acronym AS "Party",
  ROUND(SUM(m.expense_per_heading_description_per_period('Salaries', l.period.periodId)) * 1000 / SUM(m.population), 3)
    AS "Salaries per thousand inhabitants"
FROM Municipalities_Obj m INNER JOIN Leaderships_Obj l ON m.code = l.municipality.code
  INNER JOIN Parties_Obj p ON l.party.acronym = p.acronym
GROUP BY l.period.year, p.acronym
ORDER BY l.period.year, "Salaries per thousand inhabitants" DESC, p.acronym;

SELECT * FROM SalariesPerThousandInhabitants sal1
WHERE "Salaries per thousand inhabitants" = (
    SELECT MAX("Salaries per thousand inhabitants")
    FROM SalariesPerThousandInhabitants sal2
    WHERE sal1."Year" = sal2."Year"
    GROUP BY sal2."Year")
ORDER BY "Year";
  