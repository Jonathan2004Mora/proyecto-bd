-- ========================================
-- EJEMPLOS DE USO - MÓDULO TABLESPACES
-- Descripción: Ejemplos prácticos de uso de vistas y procedimientos
-- ========================================

-- ========================================
-- 1. CONSULTAS DE INFORMACIÓN
-- ========================================

-- Ver uso de todos los tablespaces
SELECT * FROM ts_tablespace_usage_vw
ORDER BY percent_used DESC;

-- Ver tablespaces con más del 80% de uso
SELECT * FROM ts_tablespace_usage_vw
WHERE percent_used > 80;

-- Ver información de datafiles de un tablespace específico
SELECT * FROM ts_datafiles_vw
WHERE tablespace_name = 'USERS';

-- Ver datafiles con autoextensión deshabilitada
SELECT * FROM ts_datafiles_vw
WHERE autoextensible = 'NO';


-- ========================================
-- 2. CREAR TABLESPACE
-- ========================================

-- Ejemplo básico: Tablespace de 100MB con autoextensión
BEGIN
    ts_create_prc(
        p_tablespace_name => 'APP_DATA',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\app_data_01.dbf',
        p_size_mb         => 100,
        p_autoextend      => 1,
        p_max_size_mb     => 1000
    );
END;
/

-- Ejemplo: Tablespace sin autoextensión (tamaño fijo)
BEGIN
    ts_create_prc(
        p_tablespace_name => 'APP_INDEXES',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\app_indexes_01.dbf',
        p_size_mb         => 200,
        p_autoextend      => 0
    );
END;
/

-- Ejemplo: Tablespace grande con autoextensión ilimitada
BEGIN
    ts_create_prc(
        p_tablespace_name => 'APP_ARCHIVE',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\app_archive_01.dbf',
        p_size_mb         => 500,
        p_autoextend      => 1,
        p_max_size_mb     => 0  -- 0 = UNLIMITED
    );
END;
/


-- ========================================
-- 3. AGREGAR DATAFILE A TABLESPACE EXISTENTE
-- ========================================

BEGIN
    ts_add_file_prc(
        p_tablespace_name => 'APP_DATA',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\app_data_02.dbf',
        p_size_mb         => 100
    );
END;
/


-- ========================================
-- 4. EXTENDER DATAFILE EXISTENTE
-- ========================================

-- Extender a tamaño específico (ej: 500MB)
BEGIN
    ts_extend_file_prc(
        p_tablespace_name => 'APP_DATA',
        p_datafile_name   => 'C:\oracle\oradata\XE\XEPDB1\app_data_01.dbf',
        p_size_mb         => 500
    );
END;
/


-- ========================================
-- 5. CONSOLIDAR ESPACIO LIBRE
-- ========================================

-- Consolidar fragmentos de espacio libre
BEGIN
    ts_coalesce_prc('APP_DATA');
END;
/


-- ========================================
-- 6. ELIMINAR TABLESPACE
-- ========================================

-- Eliminar tablespace vacío
BEGIN
    ts_drop_prc(
        p_tablespace_name    => 'APP_TEMP_TS',
        p_including_contents => 0
    );
END;
/

-- Eliminar tablespace con todo su contenido y datafiles
BEGIN
    ts_drop_prc(
        p_tablespace_name    => 'APP_OLD_DATA',
        p_including_contents => 1
    );
END;
/


-- ========================================
-- 7. FLUJO COMPLETO: CREAR Y GESTIONAR
-- ========================================

-- Paso 1: Crear tablespace
BEGIN
    ts_create_prc(
        p_tablespace_name => 'MI_TABLESPACE',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\mi_ts_01.dbf',
        p_size_mb         => 100
    );
END;
/

-- Paso 2: Verificar creación
SELECT * FROM ts_tablespace_usage_vw WHERE tablespace_name = 'MI_TABLESPACE';

-- Paso 3: Agregar más espacio si es necesario
BEGIN
    ts_add_file_prc(
        p_tablespace_name => 'MI_TABLESPACE',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\mi_ts_02.dbf',
        p_size_mb         => 50
    );
END;
/

-- Paso 4: Consolidar
BEGIN
    ts_coalesce_prc('MI_TABLESPACE');
END;
/

-- Paso 5: Verificar estado final
SELECT * FROM ts_datafiles_vw WHERE tablespace_name = 'MI_TABLESPACE';


-- ========================================
-- 8. MANTENIMIENTO Y MONITOREO
-- ========================================

-- Identificar tablespaces que necesitan atención
SELECT 
    tablespace_name,
    total_mb,
    used_mb,
    free_mb,
    percent_used,
    CASE 
        WHEN percent_used >= 90 THEN 'CRÍTICO'
        WHEN percent_used >= 80 THEN 'ADVERTENCIA'
        ELSE 'OK'
    END AS status
FROM ts_tablespace_usage_vw
ORDER BY percent_used DESC;

-- Ver crecimiento potencial con autoextensión
SELECT 
    tablespace_name,
    file_name,
    size_mb AS current_size_mb,
    max_size_mb,
    max_size_mb - size_mb AS potential_growth_mb,
    autoextensible
FROM ts_datafiles_vw
WHERE autoextensible = 'YES'
ORDER BY potential_growth_mb DESC;
