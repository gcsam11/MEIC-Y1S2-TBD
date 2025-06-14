
-- 4.c
SELECT
  h.headingId AS "Heading ID",
  h.description AS "Description",
  p.acronym AS "Party",
  ROUND(SUM(m.expense_per_heading_per_period(h.headingId, l.period.periodId)) * 1000 / SUM(m.population), 3) AS "Expense by a thousand inhabitants"
FROM Headings_Obj h,
  Municipalities_Obj m INNER JOIN Leaderships_Obj l ON m.code = l.municipality.code
  INNER JOIN Parties_Obj p ON l.party.acronym = p.acronym
WHERE h.type = 'D' -- Only expenses
GROUP BY h.headingId, h.description, p.acronym -- might be p.partyName
ORDER BY "Expense by a thousand inhabitants" DESC, h.headingId, p.acronym;

/*
SELECT
    h.headingId,
    h.description,
    l.acronym,
    p.partyName
    SUM(e.amount) * 1000 / SUM(m.population) AS "Expense by a thousand inhabitants"
FROM
  Municipalities_Obj m,
  Headings_Obj h INNER JOIN TABLE(m.expenses) e ON h.headingId = e.headingId
  INNER JOIN Leaderships_Obj l ON e.periodId = l.periodId
  INNER JOIN Parties_Obj p ON l.acronym = p.acronym
WHERE m.code = l.municipality.code
GROUP BY (h.headingId, h.description, p.acronym) -- might be p.partyName
ORDER BY h.headingId, p.acronym;
*/
