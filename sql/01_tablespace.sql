-- ============================================================
-- 1) Tablespace  homeworkts
--    1000 MB total, 3 datafiles, autoextend 10 MB, max 2000 MB
--    334 + 333 + 333 = 1000 MB
--    Run as SYSTEM (or SYSDBA)
-- ============================================================
CREATE TABLESPACE homeworkts
  DATAFILE
    'D:\University\oraclexe\app\oracle\oradata\XE\homeworkts01.dbf' SIZE 334M
      AUTOEXTEND ON NEXT 10M MAXSIZE 2000M,
    'D:\University\oraclexe\app\oracle\oradata\XE\homeworkts02.dbf' SIZE 333M
      AUTOEXTEND ON NEXT 10M MAXSIZE 2000M,
    'D:\University\oraclexe\app\oracle\oradata\XE\homeworkts03.dbf' SIZE 333M
      AUTOEXTEND ON NEXT 10M MAXSIZE 2000M
  LOGGING
  EXTENT MANAGEMENT LOCAL AUTOALLOCATE
  SEGMENT SPACE MANAGEMENT AUTO;

-- Check the result (for the report / screenshot)
COLUMN file_name FORMAT A60
SELECT file_id, file_name,
       ROUND(bytes / 1024 / 1024)          AS size_mb,
       autoextensible,
       ROUND(maxbytes / 1024 / 1024)       AS max_mb,
       ROUND(increment_by * 8192 / 1024 / 1024, 2) AS next_mb
FROM   dba_data_files
WHERE  tablespace_name = 'HOMEWORKTS';
