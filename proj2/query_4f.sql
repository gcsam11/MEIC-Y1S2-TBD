
-- 4.f
-- Get the totals of each heading
SELECT
  h.headingId,
  h.description,
  h.type,
  h.hlevel,
  SUM(m.expense_per_heading(h.headingId)) As "Expense",
  SUM(m.revenue_per_heading(h.headingId)) AS "Revenue"
FROM Headings_Obj h, Municipalities_Obj m
GROUP BY h.headingId, h.description, h.type, h.hlevel
ORDER BY h.headingId;
  