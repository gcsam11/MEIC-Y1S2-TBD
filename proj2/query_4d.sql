
-- 4.d
CREATE OR REPLACE VIEW InvestmentPerKm2PerYear AS SELECT
  l.period.year AS "Year",
  p.acronym AS "Party",
  ROUND(SUM(m.expense_per_period(l.period.periodId)) / SUM(m.area), 3) AS "Investment per km2 per year"
FROM Municipalities_Obj m INNER JOIN Leaderships_Obj l ON m.code = l.municipality.code
  INNER JOIN Parties_Obj p ON l.party.acronym = p.acronym
GROUP BY l.period.year, p.acronym;

SELECT * FROM InvestmentPerKm2PerYear inv1
WHERE "Investment per km2 per year" = (
    SELECT MAX("Investment per km2 per year")
    FROM InvestmentPerKm2PerYear inv2
    WHERE inv1."Year" = inv2."Year"
    GROUP BY inv2."Year")
ORDER BY "Year";
