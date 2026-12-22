-- ============================================================
-- Part 2 - remove all Part 2 objects (to run the scripts again)
-- Run as homeworku in SQL Developer.
-- ============================================================
BEGIN
  FOR o IN (SELECT object_name, object_type
              FROM user_objects
             WHERE object_type IN ('VIEW', 'FUNCTION', 'PROCEDURE', 'PACKAGE')) LOOP
    BEGIN
      IF o.object_type = 'PACKAGE' THEN
        EXECUTE IMMEDIATE 'DROP PACKAGE ' || o.object_name;
      ELSIF o.object_type = 'VIEW' THEN
        EXECUTE IMMEDIATE 'DROP VIEW ' || o.object_name;
      ELSE
        EXECUTE IMMEDIATE 'DROP ' || o.object_type || ' ' || o.object_name;
      END IF;
    EXCEPTION
      WHEN OTHERS THEN NULL;
    END;
  END LOOP;
END;
/

BEGIN
  FOR t IN (SELECT table_name
              FROM user_tables
             WHERE table_name IN ('AUDIT_LOG','TRANSACTION','LOAN_PAYMENT','CARD',
                                  'LOAN','CUSTOMER_ACCOUNT','EXTERNAL_CUSTOMER',
                                  'ACCOUNT','EMPLOYEE','CUSTOMER','BRANCH')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/

BEGIN
  FOR s IN (SELECT sequence_name FROM user_sequences WHERE sequence_name LIKE 'SEQ_%') LOOP
    EXECUTE IMMEDIATE 'DROP SEQUENCE ' || s.sequence_name;
  END LOOP;
END;
/
