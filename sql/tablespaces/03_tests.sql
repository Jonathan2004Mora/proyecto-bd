-- ========================================
-- PRUEBAS DEL MÓDULO DE TABLESPACES
-- Descripción: Script de pruebas para validar vistas y procedimientos
-- ========================================

SET SERVEROUTPUT ON
SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT PRUEBAS - MÓDULO TABLESPACES
PROMPT ========================================
PROMPT

-- Prueba 1: Consultar uso de tablespaces existentes
PROMPT [1] Consultando uso de tablespaces...
SELECT * FROM ts_tablespace_usage_vw;
PROMPT

-- Prueba 2: Consultar datafiles
PROMPT [2] Consultando datafiles...
SELECT tablespace_name, file_name, size_mb, autoextensible 
FROM ts_datafiles_vw
ORDER BY tablespace_name;
PROMPT

-- Prueba 3: Crear tablespace de prueba
PROMPT [3] Creando tablespace de prueba TEST_TS...
BEGIN
    ts_create_prc(
        p_tablespace_name => 'TEST_TS',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\test_ts_01.dbf',
        p_size_mb         => 50,
        p_autoextend      => 1,
        p_max_size_mb     => 200
    );
END;
/
PROMPT

-- Prueba 4: Verificar creación
PROMPT [4] Verificando creación del tablespace TEST_TS...
SELECT * FROM ts_tablespace_usage_vw WHERE tablespace_name = 'TEST_TS';
PROMPT

-- Prueba 5: Consolidar espacio
PROMPT [5] Consolidando espacio en TEST_TS...
BEGIN
    ts_coalesce_prc('TEST_TS');
END;
/
PROMPT

-- Prueba 6: Agregar datafile adicional
PROMPT [6] Agregando datafile adicional a TEST_TS...
BEGIN
    ts_add_file_prc(
        p_tablespace_name => 'TEST_TS',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\test_ts_02.dbf',
        p_size_mb         => 30
    );
END;
/
PROMPT

-- Prueba 7: Verificar datafiles del tablespace
PROMPT [7] Verificando datafiles de TEST_TS...
SELECT * FROM ts_datafiles_vw WHERE tablespace_name = 'TEST_TS';
PROMPT

-- Prueba 8: Extender primer datafile
PROMPT [8] Extendiendo primer datafile a 100MB...
DECLARE
    v_datafile VARCHAR2(500);
BEGIN
    SELECT file_name INTO v_datafile
    FROM ts_datafiles_vw
    WHERE tablespace_name = 'TEST_TS' AND ROWNUM = 1;
    
    ts_extend_file_prc(
        p_tablespace_name => 'TEST_TS',
        p_datafile_name   => v_datafile,
        p_size_mb         => 100
    );
END;
/
PROMPT

-- Prueba 9: Verificar extensión
PROMPT [9] Verificando extensión...
SELECT * FROM ts_datafiles_vw WHERE tablespace_name = 'TEST_TS';
PROMPT

-- OPCIONAL: Limpieza (descomentar para eliminar tablespace de prueba)
-- PROMPT [10] Eliminando tablespace de prueba...
-- BEGIN
--     ts_drop_prc(
--         p_tablespace_name    => 'TEST_TS',
--         p_including_contents => 1
--     );
-- END;
-- /
-- PROMPT

PROMPT ========================================
PROMPT PRUEBAS COMPLETADAS
PROMPT ========================================
PROMPT
PROMPT NOTA: Para eliminar el tablespace TEST_TS, ejecuta:
PROMPT   BEGIN ts_drop_prc('TEST_TS', 1); END;
PROMPT
