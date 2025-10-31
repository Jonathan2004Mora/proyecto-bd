-- ========================================
-- SCRIPT DE LIMPIEZA - MÓDULO TUNING
-- Descripción: Elimina todos los objetos del módulo de tuning
-- Advertencia: Este script borrará PERMANENTEMENTE los procedimientos y vistas
-- ========================================

SET SERVEROUTPUT ON;

PROMPT ========================================
PROMPT Iniciando limpieza del módulo TUNING
PROMPT ========================================
PROMPT

-- ========================================
-- ELIMINAR PROCEDIMIENTOS
-- ========================================

PROMPT Eliminando procedimientos...

DECLARE
    v_count NUMBER := 0;
    TYPE t_procedures IS TABLE OF VARCHAR2(30);
    v_procedures t_procedures := t_procedures(
        'TUN_EXPLAIN_PRC',
        'TUN_INDEX_OPS_PRC',
        'TUN_GATHER_STATS_PRC',
        'TUN_BENCHMARK_PRC'
    );
BEGIN
    FOR i IN 1..v_procedures.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP PROCEDURE ' || v_procedures(i);
            v_count := v_count + 1;
            DBMS_OUTPUT.PUT_LINE('✓ Procedimiento ' || v_procedures(i) || ' eliminado');
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -4043 THEN -- ORA-04043: object does not exist
                    DBMS_OUTPUT.PUT_LINE('○ Procedimiento ' || v_procedures(i) || ' no existe');
                ELSE
                    DBMS_OUTPUT.PUT_LINE('✗ Error al eliminar ' || v_procedures(i) || ': ' || SQLERRM);
                END IF;
        END;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Procedimientos eliminados: ' || v_count || '/' || v_procedures.COUNT);
    DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ========================================
-- ELIMINAR VISTAS
-- ========================================

PROMPT Eliminando vistas...

DECLARE
    v_count NUMBER := 0;
    TYPE t_views IS TABLE OF VARCHAR2(30);
    v_views t_views := t_views(
        'TUN_PLAN_VW',
        'TUN_SQL_SLOW_VW',
        'TUN_INDEXES_VW',
        'TUN_TABLES_NO_STATS_VW'
    );
BEGIN
    FOR i IN 1..v_views.COUNT LOOP
        BEGIN
            EXECUTE IMMEDIATE 'DROP VIEW ' || v_views(i);
            v_count := v_count + 1;
            DBMS_OUTPUT.PUT_LINE('✓ Vista ' || v_views(i) || ' eliminada');
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = -942 THEN -- ORA-00942: table or view does not exist
                    DBMS_OUTPUT.PUT_LINE('○ Vista ' || v_views(i) || ' no existe');
                ELSE
                    DBMS_OUTPUT.PUT_LINE('✗ Error al eliminar ' || v_views(i) || ': ' || SQLERRM);
                END IF;
        END;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Vistas eliminadas: ' || v_count || '/' || v_views.COUNT);
    DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ========================================
-- LIMPIAR PLANES DE EJECUCIÓN
-- ========================================

PROMPT Limpiando planes de ejecución de PLAN_TABLE...

DECLARE
    v_count NUMBER;
BEGIN
    -- Contar planes existentes
    SELECT COUNT(*) INTO v_count
    FROM plan_table
    WHERE statement_id LIKE 'TUN_%' OR statement_id IS NULL;
    
    IF v_count > 0 THEN
        -- Eliminar planes de prueba
        DELETE FROM plan_table
        WHERE statement_id LIKE 'TUN_%' OR statement_id IS NULL;
        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('✓ ' || v_count || ' planes de ejecución eliminados de PLAN_TABLE');
    ELSE
        DBMS_OUTPUT.PUT_LINE('○ No hay planes de ejecución para limpiar');
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('○ PLAN_TABLE no existe o no es accesible');
        ELSE
            DBMS_OUTPUT.PUT_LINE('✗ Error al limpiar PLAN_TABLE: ' || SQLERRM);
        END IF;
        DBMS_OUTPUT.PUT_LINE('');
END;
/

-- ========================================
-- RESUMEN FINAL
-- ========================================

PROMPT ========================================
PROMPT Limpieza del módulo TUNING completada
PROMPT ========================================
PROMPT
PROMPT Objetos eliminados:
PROMPT   - 4 Procedimientos
PROMPT   - 4 Vistas
PROMPT   - Planes de ejecución de prueba
PROMPT
PROMPT NOTA: La tabla APP_AUDIT_OPS no se elimina
PROMPT       ya que es compartida por todos los módulos.
PROMPT
PROMPT Para reinstalar el módulo, ejecute:
PROMPT   @run_all.sql
PROMPT ========================================
