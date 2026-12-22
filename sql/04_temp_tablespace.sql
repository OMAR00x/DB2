-- ============================================================
-- 4) Temporary tablespace  homeworktemp  (200 MB)
--    and make it the default temporary tablespace of the database
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
CREATE TEMPORARY TABLESPACE homeworktemp
  TEMPFILE 'D:\University\oraclexe\app\oracle\oradata\XE\homeworktemp01.dbf'
  SIZE 200M
  AUTOEXTEND OFF;

ALTER DATABASE DEFAULT TEMPORARY TABLESPACE homeworktemp;

-- Check the result
COLUMN file_name FORMAT A60
SELECT file_name, ROUND(bytes / 1024 / 1024) AS size_mb
FROM   dba_temp_files
WHERE  tablespace_name = 'HOMEWORKTEMP';

SELECT property_value AS default_temp_tablespace
FROM   database_properties
WHERE  property_name = 'DEFAULT_TEMP_TABLESPACE';
