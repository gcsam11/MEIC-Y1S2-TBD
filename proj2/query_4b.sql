
-- 4.b
-- Selects headings which are not consistent:
--   - Don't have the same type
--   - Don't have the correct hlevel
SELECT
  h.parent.headingId AS "Heading ID",
  h.headingId AS "SubHeading ID",
  h.parent.description AS "Heading Description",
  h.description AS "SubHeading Description",
  h.parent.type AS "Heading Type",
  h.type AS "SubHeading Type",
  h.parent.hlevel AS "Heading HLevel",
  h.hlevel AS "SubHeading HLevel"
FROM Headings_Obj h
WHERE h.parent IS NOT NULL
  AND (h.type <> h.parent.type
  OR  h.hlevel <> h.parent.hlevel + 1);
