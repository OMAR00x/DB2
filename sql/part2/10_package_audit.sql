-- ============================================================
-- Part 2 - Task 6: JSON audit log (package + helper functions)
-- Oracle 11g has no JSON type, so JSON text is built manually
-- and stored in CLOB columns (OLD_VALUES, NEW_VALUES).
-- No autonomous transaction here: the audit row commits or rolls
-- back together with the change that created it.
-- Run as homeworku.
-- ============================================================
CREATE OR REPLACE PACKAGE audit_pkg IS
  FUNCTION json_num  (p_value IN NUMBER)   RETURN VARCHAR2;
  FUNCTION json_str  (p_value IN VARCHAR2) RETURN VARCHAR2;
  FUNCTION json_date (p_value IN DATE)     RETURN VARCHAR2;

  PROCEDURE log_change (
    p_table IN VARCHAR2,
    p_op    IN VARCHAR2,
    p_key   IN VARCHAR2,
    p_old   IN CLOB,
    p_new   IN CLOB
  );
END audit_pkg;
/

CREATE OR REPLACE PACKAGE BODY audit_pkg IS
  -- escape special characters for JSON strings
  FUNCTION esc (p_value IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN REPLACE(
             REPLACE(
               REPLACE(
                 REPLACE(
                   REPLACE(p_value, '\', '\\'),
                   '"', '\"'),
                 CHR(13), '\r'),
               CHR(10), '\n'),
             CHR(9), '\t');
  END esc;

  FUNCTION json_num (p_value IN NUMBER) RETURN VARCHAR2 IS
  BEGIN
    IF p_value IS NULL THEN
      RETURN 'null';
    END IF;
    RETURN TO_CHAR(p_value, 'TM9', 'NLS_NUMERIC_CHARACTERS=''.,''');
  END json_num;

  FUNCTION json_str (p_value IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    IF p_value IS NULL THEN
      RETURN 'null';
    END IF;
    RETURN '"' || esc(p_value) || '"';
  END json_str;

  FUNCTION json_date (p_value IN DATE) RETURN VARCHAR2 IS
  BEGIN
    IF p_value IS NULL THEN
      RETURN 'null';
    END IF;
    RETURN '"' || TO_CHAR(p_value, 'YYYY-MM-DD HH24:MI:SS') || '"';
  END json_date;

  PROCEDURE log_change (
    p_table IN VARCHAR2,
    p_op    IN VARCHAR2,
    p_key   IN VARCHAR2,
    p_old   IN CLOB,
    p_new   IN CLOB
  ) IS
  BEGIN
    INSERT INTO audit_log (audit_id, table_name, operation_type, operation_date,
                           db_user, record_key, old_values, new_values)
    VALUES (seq_audit.NEXTVAL, p_table, p_op, SYSTIMESTAMP,
            SYS_CONTEXT('USERENV', 'SESSION_USER'), p_key, p_old, p_new);
  END log_change;
END audit_pkg;
/
