
-- 3.
CREATE OR REPLACE TYPE BODY HeadingType AS

  MEMBER FUNCTION is_decendant_or_self(p_headingId NUMBER) RETURN NUMBER IS
    parent_heading HeadingType;
  BEGIN
    IF SELF.headingId = p_headingId THEN
      RETURN 1;
    ELSE
      IF SELF.parent IS NULL THEN
        RETURN 0;
      ELSE
        SELECT DEREF(SELF.parent) INTO parent_heading FROM dual;
        RETURN parent_heading.is_decendant_or_self(p_headingId);
      END IF;
    END IF;
  END;
  
END;
/


CREATE OR REPLACE TYPE BODY MunicipalityType AS

  MEMBER FUNCTION expense_per_year (yr NUMBER) RETURN NUMBER IS
    total NUMBER := 0;
    pyear NUMBER;
  BEGIN
    FOR i IN 1 .. SELF.expenses.COUNT LOOP
      SELECT p.year INTO pyear
      FROM Periods_Obj p
      WHERE REF(p) = SELF.expenses(i).period;

      IF pyear = yr THEN
          total := total + SELF.expenses(i).amount;
      END IF;
    END LOOP;

    RETURN total;
  END;

  MEMBER FUNCTION expense_per_km2_per_year (yr NUMBER) RETURN NUMBER IS
    pyear NUMBER;
  BEGIN
    IF SELF.area IS NULL OR SELF.area = 0 THEN
      RETURN NULL;
    ELSE
      RETURN ROUND(Self.expense_per_year(yr) / SELF.area, 2);
    END IF;
  END;
  
  MEMBER FUNCTION expense_per_period(p_periodId NUMBER) RETURN NUMBER IS
    total_expense NUMBER(15,2);
  BEGIN
    SELECT NVL(SUM(e.amount), 0)
    INTO total_expense
    FROM TABLE(SELF.expenses) e
  	WHERE e.period.periodId = p_periodId;

    RETURN total_expense;
  END;

  MEMBER FUNCTION expense_per_heading(p_headingId NUMBER) RETURN NUMBER IS
    total_expense NUMBER(15,2);
  BEGIN
    SELECT NVL(SUM(e.amount), 0)
    INTO total_expense
    FROM TABLE(SELF.expenses) e
	WHERE e.heading.is_decendant_or_self(p_headingId) = 1;

    RETURN total_expense;
  END;

  MEMBER FUNCTION expense_per_heading_per_period(p_headingId NUMBER, p_periodId NUMBER) RETURN NUMBER IS
    total_expense NUMBER(15,2);
  BEGIN
    SELECT NVL(SUM(e.amount), 0)
    INTO total_expense
    FROM TABLE(SELF.expenses) e
	WHERE e.heading.is_decendant_or_self(p_headingId) = 1
  	AND e.period.periodId = p_periodId;

    RETURN total_expense;
  END;

  MEMBER FUNCTION expense_per_heading_description(p_heading_description VARCHAR2) RETURN NUMBER IS
    headingId NUMBER;
  BEGIN
    SELECT h.headingId INTO headingId
    FROM Headings_Obj h
    WHERE h.description = p_heading_description;

    RETURN Self.expense_per_heading(headingId);
  END;

  MEMBER FUNCTION expense_per_heading_description_per_period (p_heading_description VARCHAR2, p_periodId NUMBER) RETURN NUMBER IS
    headingId NUMBER;
  BEGIN
    SELECT h.headingId INTO headingId
    FROM Headings_Obj h
    WHERE h.description = p_heading_description;

    RETURN Self.expense_per_heading_per_period(headingId, p_periodId);
  END;


  MEMBER FUNCTION revenue_per_heading(p_headingId NUMBER) RETURN NUMBER IS
    total_revenue NUMBER(15,2);
  BEGIN
    SELECT NVL(SUM(r.amount), 0)
    INTO total_revenue
    FROM TABLE(SELF.revenues) r
	WHERE r.heading.is_decendant_or_self(p_headingId) = 1;

    RETURN total_revenue;
  END;

END;
/
