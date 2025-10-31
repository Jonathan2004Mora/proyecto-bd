-- ========================================
-- VISTAS PARA TUNING DE CONSULTAS
-- Módulo: Tuning
-- Descripción: Vistas para análisis de planes de ejecución y consultas lentas
-- ========================================

-- Vista 1: Plan de Ejecución
-- Muestra el plan de ejecución de forma jerárquica
CREATE OR REPLACE VIEW tun_plan_vw AS
SELECT 
    id,
    LPAD(' ', 2 * (LEVEL - 1)) || operation || ' ' || options AS operation_detail,
    object_name,
    cost,
    cardinality,
    bytes,
    cpu_cost,
    io_cost,
    time,
    partition_start,
    partition_stop,
    access_predicates,
    filter_predicates
FROM 
    plan_table
START WITH 
    id = 0
CONNECT BY 
    PRIOR id = parent_id
ORDER SIBLINGS BY 
    position;

COMMENT ON TABLE tun_plan_vw IS 'Vista del plan de ejecución con formato jerárquico';

-- Vista 2: Consultas Lentas (Top SQL)
-- Identifica las consultas que consumen más recursos
CREATE OR REPLACE VIEW tun_sql_slow_vw AS
SELECT 
    sql_id,
    sql_text,
    ROUND(elapsed_time / 1000000, 2) AS elapsed_seconds,
    executions,
    ROUND((elapsed_time / executions) / 1000000, 2) AS avg_elapsed_seconds,
    buffer_gets,
    ROUND(buffer_gets / NULLIF(executions, 0), 0) AS avg_buffer_gets,
    disk_reads,
    ROUND(disk_reads / NULLIF(executions, 0), 0) AS avg_disk_reads,
    rows_processed,
    cpu_time,
    first_load_time,
    last_active_time
FROM 
    v$sql
WHERE 
    executions > 0
    AND elapsed_time > 0
ORDER BY 
    elapsed_time DESC;

COMMENT ON TABLE tun_sql_slow_vw IS 'Vista de consultas lentas ordenadas por tiempo de ejecución';

-- Vista 3: Índices del Usuario
-- Muestra información de índices existentes
CREATE OR REPLACE VIEW tun_indexes_vw AS
SELECT 
    i.index_name,
    i.table_name,
    i.uniqueness,
    i.index_type,
    i.status,
    i.tablespace_name,
    LISTAGG(ic.column_name, ', ') WITHIN GROUP (ORDER BY ic.column_position) AS columns,
    i.last_analyzed,
    i.num_rows,
    i.leaf_blocks,
    i.distinct_keys,
    ROUND(i.clustering_factor / NULLIF(i.num_rows, 0) * 100, 2) AS clustering_factor_pct
FROM 
    user_indexes i
LEFT JOIN 
    user_ind_columns ic ON i.index_name = ic.index_name
GROUP BY 
    i.index_name,
    i.table_name,
    i.uniqueness,
    i.index_type,
    i.status,
    i.tablespace_name,
    i.last_analyzed,
    i.num_rows,
    i.leaf_blocks,
    i.distinct_keys,
    i.clustering_factor
ORDER BY 
    i.table_name, i.index_name;

COMMENT ON TABLE tun_indexes_vw IS 'Vista de índices con información de columnas y estadísticas';

-- Vista 4: Tablas sin Estadísticas
-- Identifica tablas que necesitan análisis
CREATE OR REPLACE VIEW tun_tables_no_stats_vw AS
SELECT 
    table_name,
    num_rows,
    blocks,
    avg_row_len,
    last_analyzed,
    CASE 
        WHEN last_analyzed IS NULL THEN 'NUNCA'
        WHEN last_analyzed < SYSDATE - 30 THEN 'ANTIGUA (>30 dias)'
        WHEN last_analyzed < SYSDATE - 7 THEN 'DESACTUALIZADA (>7 dias)'
        ELSE 'OK'
    END AS stats_status,
    ROUND((SYSDATE - NVL(last_analyzed, SYSDATE - 365)) ) AS days_since_analyzed
FROM 
    user_tables
WHERE 
    last_analyzed IS NULL 
    OR last_analyzed < SYSDATE - 7
ORDER BY 
    days_since_analyzed DESC;

COMMENT ON TABLE tun_tables_no_stats_vw IS 'Tablas sin estadísticas o con estadísticas antiguas';

-- Verificación
SELECT 'Vista tun_plan_vw creada' AS status FROM dual
UNION ALL
SELECT 'Vista tun_sql_slow_vw creada' AS status FROM dual
UNION ALL
SELECT 'Vista tun_indexes_vw creada' AS status FROM dual
UNION ALL
SELECT 'Vista tun_tables_no_stats_vw creada' AS status FROM dual;

-- Ejemplos de uso:
-- SELECT * FROM tun_sql_slow_vw WHERE ROWNUM <= 10;
-- SELECT * FROM tun_indexes_vw WHERE table_name = 'EMPLOYEES';
-- SELECT * FROM tun_tables_no_stats_vw;
