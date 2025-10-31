-- ========================================
-- PROCEDIMIENTOS PARA TUNING DE CONSULTAS
-- Módulo: Tuning
-- Descripción: Procedimientos para análisis y optimización de SQL
-- ========================================

-- Procedimiento 1: Explain Plan
-- Genera el plan de ejecución para una consulta
CREATE OR REPLACE PROCEDURE tun_explain_prc (
    p_sql_query   IN VARCHAR2,
    p_statement_id IN VARCHAR2 DEFAULT 'PLAN_'||TO_CHAR(SYSDATE, 'YYYYMMDDHH24MISS')
)
AS
    v_sql VARCHAR2(4000);
BEGIN
    -- Limpiar plan anterior con el mismo ID
    DELETE FROM plan_table WHERE statement_id = p_statement_id;
    
    -- Generar plan de ejecución
    v_sql := 'EXPLAIN PLAN SET STATEMENT_ID = ''' || p_statement_id || ''' FOR ' || p_sql_query;
    
    EXECUTE IMMEDIATE v_sql;
    
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Plan de ejecucion generado con ID: ' || p_statement_id);
    DBMS_OUTPUT.PUT_LINE('Consultar: SELECT * FROM tun_plan_vw WHERE statement_id = ''' || p_statement_id || '''');
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TUNING', 'EXPLAIN_PLAN', USER, 'SUCCESS', 
                'Plan generado para statement_id: ' || p_statement_id);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error generando plan: ' || SQLERRM);
        RAISE;
END tun_explain_prc;
/

-- Procedimiento 2: Operaciones con Índices
-- Crea, reconstruye, analiza o elimina índices
CREATE OR REPLACE PROCEDURE tun_index_ops_prc (
    p_operation IN VARCHAR2,  -- CREATE, REBUILD, DROP, ANALYZE
    p_schema    IN VARCHAR2,
    p_table     IN VARCHAR2,
    p_index     IN VARCHAR2,
    p_columns   IN VARCHAR2 DEFAULT NULL  -- Columnas separadas por coma (para CREATE)
)
AS
    v_sql VARCHAR2(4000);
    v_full_index VARCHAR2(100);
BEGIN
    v_full_index := p_schema || '.' || p_index;
    
    CASE UPPER(p_operation)
        WHEN 'CREATE' THEN
            IF p_columns IS NULL THEN
                RAISE_APPLICATION_ERROR(-20001, 'Para CREATE se requiere especificar columnas');
            END IF;
            
            v_sql := 'CREATE INDEX ' || v_full_index || 
                     ' ON ' || p_schema || '.' || p_table || 
                     ' (' || p_columns || ')';
            
            EXECUTE IMMEDIATE v_sql;
            DBMS_OUTPUT.PUT_LINE('Indice ' || p_index || ' creado exitosamente');
            
        WHEN 'REBUILD' THEN
            v_sql := 'ALTER INDEX ' || v_full_index || ' REBUILD ONLINE';
            EXECUTE IMMEDIATE v_sql;
            DBMS_OUTPUT.PUT_LINE('Indice ' || p_index || ' reconstruido');
            
        WHEN 'DROP' THEN
            v_sql := 'DROP INDEX ' || v_full_index;
            EXECUTE IMMEDIATE v_sql;
            DBMS_OUTPUT.PUT_LINE('Indice ' || p_index || ' eliminado');
            
        WHEN 'ANALYZE' THEN
            v_sql := 'ANALYZE INDEX ' || v_full_index || ' VALIDATE STRUCTURE';
            EXECUTE IMMEDIATE v_sql;
            DBMS_OUTPUT.PUT_LINE('Indice ' || p_index || ' analizado');
            
        ELSE
            RAISE_APPLICATION_ERROR(-20002, 'Operacion invalida: ' || p_operation);
    END CASE;
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TUNING', 'INDEX_' || UPPER(p_operation), USER, 'SUCCESS', 
                'Indice: ' || p_index || ' en tabla ' || p_table);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error en operacion de indice: ' || SQLERRM);
        RAISE;
END tun_index_ops_prc;
/

-- Procedimiento 3: Actualizar Estadísticas
-- Recopila estadísticas de tablas e índices
CREATE OR REPLACE PROCEDURE tun_gather_stats_prc (
    p_schema IN VARCHAR2,
    p_table  IN VARCHAR2 DEFAULT NULL  -- NULL = todas las tablas del schema
)
AS
    v_table_count NUMBER := 0;
BEGIN
    IF p_table IS NOT NULL THEN
        -- Estadísticas de tabla específica
        DBMS_STATS.GATHER_TABLE_STATS(
            ownname          => p_schema,
            tabname          => p_table,
            estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
            method_opt       => 'FOR ALL COLUMNS SIZE AUTO',
            degree           => DBMS_STATS.DEFAULT_DEGREE,
            cascade          => TRUE  -- Incluye índices
        );
        
        DBMS_OUTPUT.PUT_LINE('Estadisticas recopiladas para tabla: ' || p_schema || '.' || p_table);
        v_table_count := 1;
    ELSE
        -- Estadísticas de todo el schema
        DBMS_STATS.GATHER_SCHEMA_STATS(
            ownname          => p_schema,
            estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE,
            method_opt       => 'FOR ALL COLUMNS SIZE AUTO',
            degree           => DBMS_STATS.DEFAULT_DEGREE,
            cascade          => TRUE
        );
        
        SELECT COUNT(*) INTO v_table_count
        FROM all_tables
        WHERE owner = p_schema;
        
        DBMS_OUTPUT.PUT_LINE('Estadisticas recopiladas para schema: ' || p_schema);
        DBMS_OUTPUT.PUT_LINE('Tablas procesadas: ' || v_table_count);
    END IF;
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TUNING', 'GATHER_STATS', USER, 'SUCCESS', 
                'Schema: ' || p_schema || ', Tabla: ' || NVL(p_table, 'TODAS') ||
                ', Tablas procesadas: ' || v_table_count);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error recopilando estadisticas: ' || SQLERRM);
        RAISE;
END tun_gather_stats_prc;
/

-- Procedimiento 4: Benchmark de Consulta
-- Mide el tiempo de ejecución de una consulta
CREATE OR REPLACE PROCEDURE tun_benchmark_prc (
    p_sql_query  IN VARCHAR2,
    p_iterations IN NUMBER DEFAULT 10
)
AS
    v_start_time    TIMESTAMP;
    v_end_time      TIMESTAMP;
    v_elapsed_ms    NUMBER;
    v_total_time_ms NUMBER := 0;
    v_min_time_ms   NUMBER := 999999999;
    v_max_time_ms   NUMBER := 0;
    v_avg_time_ms   NUMBER;
    TYPE t_refcursor IS REF CURSOR;
    v_cursor        t_refcursor;
BEGIN
    DBMS_OUTPUT.PUT_LINE('Ejecutando benchmark con ' || p_iterations || ' iteraciones...');
    DBMS_OUTPUT.PUT_LINE('Consulta: ' || SUBSTR(p_sql_query, 1, 100) || '...');
    DBMS_OUTPUT.PUT_LINE('');
    
    FOR i IN 1..p_iterations LOOP
        v_start_time := SYSTIMESTAMP;
        
        -- Ejecutar consulta
        OPEN v_cursor FOR p_sql_query;
        CLOSE v_cursor;
        
        v_end_time := SYSTIMESTAMP;
        
        -- Calcular tiempo transcurrido en milisegundos
        v_elapsed_ms := EXTRACT(SECOND FROM (v_end_time - v_start_time)) * 1000;
        
        v_total_time_ms := v_total_time_ms + v_elapsed_ms;
        
        IF v_elapsed_ms < v_min_time_ms THEN
            v_min_time_ms := v_elapsed_ms;
        END IF;
        
        IF v_elapsed_ms > v_max_time_ms THEN
            v_max_time_ms := v_elapsed_ms;
        END IF;
        
        DBMS_OUTPUT.PUT_LINE('Iteracion ' || i || ': ' || v_elapsed_ms || ' ms');
    END LOOP;
    
    v_avg_time_ms := v_total_time_ms / p_iterations;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('=== RESULTADOS ===');
    DBMS_OUTPUT.PUT_LINE('Tiempo total: ' || v_total_time_ms || ' ms');
    DBMS_OUTPUT.PUT_LINE('Tiempo promedio: ' || ROUND(v_avg_time_ms, 2) || ' ms');
    DBMS_OUTPUT.PUT_LINE('Tiempo minimo: ' || v_min_time_ms || ' ms');
    DBMS_OUTPUT.PUT_LINE('Tiempo maximo: ' || v_max_time_ms || ' ms');
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message, details)
        VALUES ('TUNING', 'BENCHMARK', USER, 'SUCCESS', 
                'Iteraciones: ' || p_iterations || ', Promedio: ' || ROUND(v_avg_time_ms, 2) || ' ms',
                'Min: ' || v_min_time_ms || ' ms, Max: ' || v_max_time_ms || ' ms, SQL: ' || 
                SUBSTR(p_sql_query, 1, 500));
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error en benchmark: ' || SQLERRM);
        RAISE;
END tun_benchmark_prc;
/

-- Verificación
SELECT 'Procedimiento tun_explain_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento tun_index_ops_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento tun_gather_stats_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento tun_benchmark_prc creado' AS status FROM dual;
