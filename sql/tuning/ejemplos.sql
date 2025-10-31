-- ========================================
-- EJEMPLOS DE USO - MÓDULO TUNING
-- Descripción: Ejemplos prácticos de optimización de consultas
-- ========================================

-- ========================================
-- 1. ANÁLISIS DE CONSULTAS LENTAS
-- ========================================

-- Ver las 10 consultas más lentas del sistema
SELECT 
    sql_id,
    SUBSTR(sql_text, 1, 100) AS sql_text,
    elapsed_seconds,
    executions,
    avg_elapsed_seconds,
    buffer_gets,
    disk_reads
FROM tun_sql_slow_vw
WHERE ROWNUM <= 10;

-- Buscar consultas específicas que usan una tabla
SELECT *
FROM tun_sql_slow_vw
WHERE UPPER(sql_text) LIKE '%EMPLOYEES%'
AND ROWNUM <= 5;


-- ========================================
-- 2. GENERAR Y ANALIZAR PLANES DE EJECUCIÓN
-- ========================================

-- Ejemplo 1: Plan básico de SELECT
BEGIN
    tun_explain_prc(
        p_sql_query   => 'SELECT * FROM employees WHERE department_id = 10',
        p_statement_id => 'EMP_BY_DEPT'
    );
END;
/

-- Ver el plan generado
SELECT id, operation_detail, object_name, cost, cardinality
FROM tun_plan_vw
WHERE statement_id = 'EMP_BY_DEPT';

-- Ejemplo 2: Plan de consulta compleja con JOIN
BEGIN
    tun_explain_prc(
        p_sql_query   => 'SELECT e.employee_id, e.last_name, d.department_name 
                          FROM employees e 
                          JOIN departments d ON e.department_id = d.department_id 
                          WHERE e.salary > 10000',
        p_statement_id => 'EMP_DEPT_JOIN'
    );
END;
/

SELECT id, operation_detail, object_name, cost
FROM tun_plan_vw
WHERE statement_id = 'EMP_DEPT_JOIN';


-- ========================================
-- 3. GESTIÓN DE ÍNDICES
-- ========================================

-- Ver índices existentes
SELECT index_name, table_name, uniqueness, status, columns
FROM tun_indexes_vw
ORDER BY table_name, index_name;

-- Ver índices de una tabla específica
SELECT *
FROM tun_indexes_vw
WHERE table_name = 'EMPLOYEES';

-- Crear un índice
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_index_ops_prc(
        p_operation => 'CREATE',
        p_schema    => v_schema,
        p_table     => 'EMPLOYEES',
        p_index     => 'IDX_EMP_SALARY',
        p_columns   => 'SALARY'
    );
END;
/

-- Crear índice compuesto
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_index_ops_prc(
        p_operation => 'CREATE',
        p_schema    => v_schema,
        p_table     => 'EMPLOYEES',
        p_index     => 'IDX_EMP_DEPT_JOB',
        p_columns   => 'DEPARTMENT_ID, JOB_ID'
    );
END;
/

-- Reconstruir índice (útil para desfragmentación)
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_index_ops_prc(
        p_operation => 'REBUILD',
        p_schema    => v_schema,
        p_table     => 'EMPLOYEES',
        p_index     => 'IDX_EMP_SALARY'
    );
END;
/

-- Eliminar índice
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_index_ops_prc(
        p_operation => 'DROP',
        p_schema    => v_schema,
        p_table     => 'EMPLOYEES',
        p_index     => 'IDX_EMP_SALARY'
    );
END;
/


-- ========================================
-- 4. ACTUALIZAR ESTADÍSTICAS
-- ========================================

-- Actualizar estadísticas de una tabla específica
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_gather_stats_prc(
        p_schema => v_schema,
        p_table  => 'EMPLOYEES'
    );
END;
/

-- Actualizar estadísticas de todas las tablas del schema
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    tun_gather_stats_prc(
        p_schema => v_schema,
        p_table  => NULL
    );
END;
/

-- Ver tablas que necesitan actualizar estadísticas
SELECT *
FROM tun_tables_no_stats_vw
WHERE stats_status IN ('NUNCA', 'ANTIGUA (>30 dias)');


-- ========================================
-- 5. BENCHMARK Y COMPARACIÓN
-- ========================================

-- Ejemplo 1: Benchmark básico
BEGIN
    tun_benchmark_prc(
        p_sql_query  => 'SELECT COUNT(*) FROM employees',
        p_iterations => 10
    );
END;
/

-- Ejemplo 2: Comparar rendimiento ANTES de crear índice
BEGIN
    tun_benchmark_prc(
        p_sql_query  => 'SELECT * FROM employees WHERE salary > 5000',
        p_iterations => 20
    );
END;
/

-- Crear índice
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    tun_index_ops_prc('CREATE', v_schema, 'EMPLOYEES', 'IDX_EMP_SAL2', 'SALARY');
END;
/

-- Comparar rendimiento DESPUÉS de crear índice
BEGIN
    tun_benchmark_prc(
        p_sql_query  => 'SELECT * FROM employees WHERE salary > 5000',
        p_iterations => 20
    );
END;
/


-- ========================================
-- 6. WORKFLOW COMPLETO DE OPTIMIZACIÓN
-- ========================================

-- Paso 1: Identificar consulta lenta
SELECT sql_id, SUBSTR(sql_text, 1, 100) AS sql_text, elapsed_seconds
FROM tun_sql_slow_vw
WHERE ROWNUM <= 1;

-- Paso 2: Obtener el SQL completo (copiar el sql_id de arriba)
-- SELECT sql_text FROM v$sql WHERE sql_id = 'tu_sql_id_aqui';

-- Paso 3: Generar plan de ejecución
BEGIN
    tun_explain_prc(
        p_sql_query   => 'TU_CONSULTA_AQUI',
        p_statement_id => 'ANALYSIS_001'
    );
END;
/

-- Paso 4: Analizar el plan
SELECT id, operation_detail, object_name, cost, cardinality
FROM tun_plan_vw
WHERE statement_id = 'ANALYSIS_001';

-- Paso 5: Si detectas full table scan, considera crear índice
-- (basado en las columnas del WHERE, JOIN, ORDER BY)

-- Paso 6: Actualizar estadísticas si están desactualizadas
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    tun_gather_stats_prc(v_schema, 'TU_TABLA');
END;
/

-- Paso 7: Benchmark antes y después
BEGIN
    tun_benchmark_prc('TU_CONSULTA_OPTIMIZADA', 15);
END;
/


-- ========================================
-- 7. MANTENIMIENTO DE ÍNDICES
-- ========================================

-- Ver índices que podrían necesitar reconstrucción
-- (clustering_factor alto indica fragmentación)
SELECT 
    index_name,
    table_name,
    clustering_factor_pct,
    leaf_blocks,
    status
FROM tun_indexes_vw
WHERE clustering_factor_pct > 80
ORDER BY clustering_factor_pct DESC;

-- Reconstruir índices fragmentados
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    
    FOR idx IN (
        SELECT index_name, table_name
        FROM tun_indexes_vw
        WHERE clustering_factor_pct > 80
    ) LOOP
        tun_index_ops_prc('REBUILD', v_schema, idx.table_name, idx.index_name);
    END LOOP;
END;
/
