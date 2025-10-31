-- ========================================
-- VISTAS PARA ADMINISTRACIÓN DE TABLESPACES
-- Módulo: Tablespaces
-- Descripción: Vistas para consultar uso y estado de tablespaces
-- ========================================

-- Vista 1: Uso de Tablespaces
-- Muestra el espacio total, usado, libre y porcentaje de uso
CREATE OR REPLACE VIEW ts_tablespace_usage_vw AS
SELECT 
    df.tablespace_name,
    ROUND(df.total_mb, 2) AS total_mb,
    ROUND(df.total_mb - NVL(fs.free_mb, 0), 2) AS used_mb,
    ROUND(NVL(fs.free_mb, 0), 2) AS free_mb,
    ROUND(((df.total_mb - NVL(fs.free_mb, 0)) / df.total_mb) * 100, 2) AS percent_used
FROM
    (
        -- Espacio total por tablespace
        SELECT 
            tablespace_name,
            SUM(bytes) / 1024 / 1024 AS total_mb
        FROM 
            dba_data_files
        GROUP BY 
            tablespace_name
    ) df
LEFT JOIN
    (
        -- Espacio libre por tablespace
        SELECT 
            tablespace_name,
            SUM(bytes) / 1024 / 1024 AS free_mb
        FROM 
            dba_free_space
        GROUP BY 
            tablespace_name
    ) fs ON df.tablespace_name = fs.tablespace_name
ORDER BY 
    percent_used DESC;

COMMENT ON TABLE ts_tablespace_usage_vw IS 'Vista de uso de tablespaces con métricas de espacio';

-- Vista 2: Datafiles de Tablespaces
-- Muestra información detallada de cada datafile
CREATE OR REPLACE VIEW ts_datafiles_vw AS
SELECT 
    tablespace_name,
    file_name,
    file_id,
    ROUND(bytes / 1024 / 1024, 2) AS size_mb,
    ROUND(maxbytes / 1024 / 1024, 2) AS max_size_mb,
    autoextensible,
    status,
    online_status
FROM 
    dba_data_files
ORDER BY 
    tablespace_name, file_id;

COMMENT ON TABLE ts_datafiles_vw IS 'Vista de datafiles con información de tamaño y autoextensión';

-- Verificación
SELECT 'Vista ts_tablespace_usage_vw creada' AS status FROM dual
UNION ALL
SELECT 'Vista ts_datafiles_vw creada' AS status FROM dual;

-- Ejemplos de uso:
-- SELECT * FROM ts_tablespace_usage_vw;
-- SELECT * FROM ts_datafiles_vw WHERE tablespace_name = 'USERS';
