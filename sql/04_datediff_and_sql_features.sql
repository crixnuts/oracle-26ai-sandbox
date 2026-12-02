-- 04_datediff_and_sql_features.sql
-- Date differences, plus some newer SQL conveniences from 23ai/26ai.

-- ---------------------------------------------------------------
-- Date differences
-- ---------------------------------------------------------------
-- Oracle has traditionally had no DATEDIFF(). The idioms:

-- DATE - DATE returns days (fractional).
SELECT DATE '2026-03-01' - DATE '2026-01-01' AS days_between FROM dual;

-- Whole months (fractional result, so TRUNC it).
SELECT TRUNC(MONTHS_BETWEEN(DATE '2026-03-15', DATE '2025-12-01')) AS whole_months FROM dual;

-- TIMESTAMP - TIMESTAMP returns an INTERVAL; pull out the parts.
SELECT EXTRACT(DAY    FROM d) AS days,
       EXTRACT(HOUR   FROM d) AS hours,
       EXTRACT(MINUTE FROM d) AS minutes
FROM  (SELECT TIMESTAMP '2026-01-02 12:30:00' - TIMESTAMP '2026-01-01 08:00:00' AS d FROM dual);

-- TODO(verify on your version): check whether your release accepts a native
-- DATEDIFF-style function before relying on it; the idioms above always work.

-- ---------------------------------------------------------------
-- 23ai/26ai conveniences
-- ---------------------------------------------------------------
-- SELECT without FROM dual
SELECT 1 + 1 AS two;

-- IF [NOT] EXISTS on DDL
DROP TABLE IF EXISTS t_demo PURGE;
CREATE TABLE IF NOT EXISTS t_demo (
  id     NUMBER,
  name   VARCHAR2(30),
  active BOOLEAN            -- native BOOLEAN datatype
);

-- Multi-row INSERT
INSERT INTO t_demo VALUES (1, 'alpha', TRUE), (2, 'beta', FALSE), (3, 'gamma', TRUE);
COMMIT;

-- Boolean in WHERE, GROUP BY with column alias
SELECT active, COUNT(*) AS n
FROM   t_demo
GROUP  BY active;

SELECT UPPER(name) AS shout, COUNT(*) AS n
FROM   t_demo
GROUP  BY shout;

-- Table value constructor
SELECT * FROM (VALUES (1, 'x'), (2, 'y')) AS v(id, label);

-- Clean up
DROP TABLE IF EXISTS t_demo PURGE;
