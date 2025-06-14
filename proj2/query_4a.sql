
-- 4.a
SELECT
  m.code AS "Municipality",
  e.heading.description AS "Description",
  e.period.year AS "Year",
  e.period.quarter AS "Quarter",
  m.expense_per_heading_per_period(e.heading.headingId, e.period.periodId) AS "Total Expense",
  m.population AS "Population"
FROM Municipalities_Obj m,
  TABLE(m.expenses) e
WHERE m.geolevel IS NULL -- actual municipalities
ORDER BY m.population DESC;
