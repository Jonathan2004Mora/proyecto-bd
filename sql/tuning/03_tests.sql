-- ========================================
-- PRUEBAS DEL MÓDULO DE TUNING
-- Descripción: Script de pruebas para validar vistas y procedimientos
-- ========================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200
SET PAGESIZE 100

PROMPT ========================================
PROMPT PRUEBAS - MÓDULO TUNING
PROMPT ========================================
PROMPT

-- Prueba 1: Consultar SQL lentas
PROMPT [1] Consultando Top 5 SQL lentas...
SELECT 
    sql_id,
    SUBSTR(sql_text, 1, 80) AS sql_text,
    elapsed_seconds,
    executions,
    avg_elapsed_seconds
FROM tun_sql_slow_vw
WHERE ROWNUM <= 5;
PROMPT

-- Prueba 2: Ver índices existentes
PROMPT [2] Consultando indices existentes...
SELECT index_name, table_name, uniqueness, status, columns
FROM tun_indexes_vw
WHERE ROWNUM <= 10;
PROMPT

-- Prueba 3: Tablas sin estadísticas
PROMPT [3] Verificando tablas sin estadisticas actualizadas...
SELECT table_name, stats_status, days_since_analyzed
FROM tun_tables_no_stats_vw
WHERE ROWNUM <= 5;
PROMPT

-- Prueba 4: Generar plan de ejecución
PROMPT [4] Generando plan de ejecucion de una consulta simple...
BEGIN
    tun_explain_prc(
        p_sql_query   => 'SELECT * FROM user_tables WHERE ROWNUM <= 10',
        p_statement_id => 'TEST_PLAN_001'
    );
END;
/
PROMPT

-- Prueba 5: Ver el plan generado
PROMPT [5] Consultando plan generado...
SELECT id, operation_detail, object_name, cost
FROM tun_plan_vw
WHERE statement_id = 'TEST_PLAN_001';
PROMPT

-- Prueba 6: Actualizar estadísticas de una tabla
PROMPT [6] Actualizando estadisticas del usuario actual...
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    tun_gather_stats_prc(
        p_schema => v_schema,
        p_table  => NULL  -- Todas las tablas
    );
END;
/
PROMPT

-- Prueba 7: Benchmark de una consulta
PROMPT [7] Ejecutando benchmark de consulta...
BEGIN
    tun_benchmark_prc(
        p_sql_query  => 'SELECT COUNT(*) FROM user_objects',
        p_iterations => 5
    );
END;
/
PROMPT

-- Prueba 8: Crear índice de prueba (si no existe)
PROMPT [8] Creando indice de prueba...
DECLARE
    v_schema VARCHAR2(30);
    v_exists NUMBER;
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    -- Verificar si ya existe
    SELECT COUNT(*) INTO v_exists
    FROM user_indexes
    WHERE index_name = 'IDX_TEST_AUDIT_MODULE';
    
    IF v_exists = 0 THEN
        tun_index_ops_prc(
            p_operation => 'CREATE',
            p_schema    => v_schema,
            p_table     => 'APP_AUDIT_OPS',
            p_index     => 'IDX_TEST_AUDIT_MODULE',
            p_columns   => 'MODULE, TIMESTAMP'
        );
    ELSE
        DBMS_OUTPUT.PUT_LINE('El indice ya existe, omitiendo creacion');
    END IF;
END;
/
PROMPT

-- Prueba 9: Reconstruir índice
PROMPT [9] Reconstruyendo indice de prueba...
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_index_ops_prc(
        p_operation => 'REBUILD',
        p_schema    => v_schema,
        p_table     => 'APP_AUDIT_OPS',
        p_index     => 'IDX_TEST_AUDIT_MODULE'
    );
END;
/
PROMPT

-- OPCIONAL: Limpieza (descomentar para eliminar índice de prueba)
-- PROMPT [10] Eliminando indice de prueba...
-- DECLARE
--     v_schema VARCHAR2(30);
-- BEGIN
--     SELECT USER INTO v_schema FROM dual;
--     
--     tun_index_ops_prc(
--         p_operation => 'DROP',
--         p_schema    => v_schema,
--         p_table     => 'APP_AUDIT_OPS',
--         p_index     => 'IDX_TEST_AUDIT_MODULE'
--     );
-- END;
-- /
-- PROMPT

PROMPT ========================================
PROMPT PRUEBAS COMPLETADAS
PROMPT ========================================
PROMPT
PROMPT NOTA: Para eliminar el indice de prueba, ejecuta:
PROMPT   DROP INDEX IDX_TEST_AUDIT_MODULE;
PROMPT
