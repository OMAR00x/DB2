-- ============================================================
-- 3) Memory: actual size allocated now for each memory component
-- ============================================================
SHOW PARAMETER memory_target
SHOW PARAMETER sga_target
SHOW PARAMETER pga_aggregate_target

-- SGA breakdown (buffer cache, shared pool, redo, ...)
SELECT name, ROUND(bytes / 1024 / 1024, 2) AS size_mb
FROM   v$sgainfo
ORDER  BY bytes DESC;

-- Dynamic memory components (current allocated size)
COLUMN component FORMAT A40
SELECT component, ROUND(current_size / 1024 / 1024, 2) AS current_mb
FROM   v$memory_dynamic_components
WHERE  current_size > 0
ORDER  BY current_size DESC;

-- PGA (program memory) allocation
SELECT name, ROUND(value / 1024 / 1024, 2) AS size_mb
FROM   v$pgastat
WHERE  name IN ('aggregate PGA target parameter',
                'total PGA allocated',
                'maximum PGA allocated',
                'total PGA inuse');
