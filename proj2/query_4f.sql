
-- 4.f
-- Calculate the totals of each heading
SELECT
  h.headingId AS "Heading ID",
  h.description AS "Description",
  h.type AS "Type",
  h.hlevel AS "H Level",
  SUM(m.expense_per_heading(h.headingId)) AS "Expense",
  SUM(m.revenue_per_heading(h.headingId)) AS "Revenue"
FROM Headings_Obj h, Municipalities_Obj m
GROUP BY h.headingId, h.description, h.type, h.hlevel
ORDER BY h.headingId;
  