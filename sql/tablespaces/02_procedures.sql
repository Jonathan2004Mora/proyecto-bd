-- ========================================
-- PROCEDIMIENTOS PARA ADMINISTRACIÓN DE TABLESPACES
-- Módulo: Tablespaces
-- Descripción: Procedimientos almacenados para operaciones CRUD
-- ========================================

-- Procedimiento 1: Crear Tablespace
-- Crea un nuevo tablespace con datafile y opciones de autoextensión
CREATE OR REPLACE PROCEDURE ts_create_prc (
    p_tablespace_name IN VARCHAR2,
    p_datafile_path   IN VARCHAR2,
    p_size_mb         IN NUMBER DEFAULT 100,
    p_autoextend      IN NUMBER DEFAULT 1,  -- 1=SI, 0=NO
    p_max_size_mb     IN NUMBER DEFAULT 0   -- 0=UNLIMITED
)
AS
    v_sql VARCHAR2(4000);
    v_max_clause VARCHAR2(100);
BEGIN
    -- Construir cláusula de tamaño máximo
    IF p_max_size_mb > 0 THEN
        v_max_clause := 'MAXSIZE ' || p_max_size_mb || 'M';
    ELSE
        v_max_clause := 'MAXSIZE UNLIMITED';
    END IF;
    
    -- Construir sentencia DDL
    v_sql := 'CREATE TABLESPACE ' || p_tablespace_name || 
             ' DATAFILE ''' || p_datafile_path || '''' ||
             ' SIZE ' || p_size_mb || 'M';
    
    -- Agregar autoextensión si está habilitada
    IF p_autoextend = 1 THEN
        v_sql := v_sql || ' AUTOEXTEND ON NEXT 10M ' || v_max_clause;
    ELSE
        v_sql := v_sql || ' AUTOEXTEND OFF';
    END IF;
    
    -- Opciones adicionales
    v_sql := v_sql || ' EXTENT MANAGEMENT LOCAL AUTOALLOCATE';
    v_sql := v_sql || ' SEGMENT SPACE MANAGEMENT AUTO';
    
    -- Ejecutar
    EXECUTE IMMEDIATE v_sql;
    
    DBMS_OUTPUT.PUT_LINE('Tablespace ' || p_tablespace_name || ' creado exitosamente');
    
    -- Registrar en auditoría (si existe la tabla)
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TABLESPACES', 'CREATE', USER, 'SUCCESS', 
                'Tablespace ' || p_tablespace_name || ' creado');
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            NULL; -- Tabla de auditoría aún no existe
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error creando tablespace: ' || SQLERRM);
        RAISE;
END ts_create_prc;
/

-- Procedimiento 2: Extender Datafile
-- Aumenta el tamaño de un datafile existente
CREATE OR REPLACE PROCEDURE ts_extend_file_prc (
    p_tablespace_name IN VARCHAR2,
    p_datafile_name   IN VARCHAR2,
    p_size_mb         IN NUMBER
)
AS
    v_sql VARCHAR2(4000);
BEGIN
    -- Construir y ejecutar sentencia de extensión
    v_sql := 'ALTER DATABASE DATAFILE ''' || p_datafile_name || '''' ||
             ' RESIZE ' || p_size_mb || 'M';
    
    EXECUTE IMMEDIATE v_sql;
    
    DBMS_OUTPUT.PUT_LINE('Datafile extendido a ' || p_size_mb || 'MB');
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TABLESPACES', 'EXTEND', USER, 'SUCCESS', 
                'Datafile ' || p_datafile_name || ' extendido a ' || p_size_mb || 'MB');
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error extendiendo datafile: ' || SQLERRM);
        RAISE;
END ts_extend_file_prc;
/

-- Procedimiento 3: Agregar Datafile a Tablespace
-- Agrega un nuevo datafile a un tablespace existente
CREATE OR REPLACE PROCEDURE ts_add_file_prc (
    p_tablespace_name IN VARCHAR2,
    p_datafile_path   IN VARCHAR2,
    p_size_mb         IN NUMBER DEFAULT 100
)
AS
    v_sql VARCHAR2(4000);
BEGIN
    v_sql := 'ALTER TABLESPACE ' || p_tablespace_name ||
             ' ADD DATAFILE ''' || p_datafile_path || '''' ||
             ' SIZE ' || p_size_mb || 'M' ||
             ' AUTOEXTEND ON NEXT 10M MAXSIZE UNLIMITED';
    
    EXECUTE IMMEDIATE v_sql;
    
    DBMS_OUTPUT.PUT_LINE('Datafile agregado al tablespace ' || p_tablespace_name);
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TABLESPACES', 'ADD_FILE', USER, 'SUCCESS', 
                'Datafile agregado a ' || p_tablespace_name);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error agregando datafile: ' || SQLERRM);
        RAISE;
END ts_add_file_prc;
/

-- Procedimiento 4: Coalesce (Consolidar espacio libre)
-- Consolida fragmentos de espacio libre en un tablespace
CREATE OR REPLACE PROCEDURE ts_coalesce_prc (
    p_tablespace_name IN VARCHAR2
)
AS
    v_sql VARCHAR2(4000);
BEGIN
    v_sql := 'ALTER TABLESPACE ' || p_tablespace_name || ' COALESCE';
    
    EXECUTE IMMEDIATE v_sql;
    
    DBMS_OUTPUT.PUT_LINE('Tablespace ' || p_tablespace_name || ' consolidado');
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TABLESPACES', 'COALESCE', USER, 'SUCCESS', 
                'Tablespace ' || p_tablespace_name || ' consolidado');
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error consolidando tablespace: ' || SQLERRM);
        RAISE;
END ts_coalesce_prc;
/

-- Procedimiento 5: Eliminar Tablespace
-- Elimina un tablespace con opción de incluir contenidos
CREATE OR REPLACE PROCEDURE ts_drop_prc (
    p_tablespace_name    IN VARCHAR2,
    p_including_contents IN NUMBER DEFAULT 1  -- 1=SI, 0=NO
)
AS
    v_sql VARCHAR2(4000);
    v_exists NUMBER;
BEGIN
    -- Verificar que el tablespace existe
    SELECT COUNT(*)
    INTO v_exists
    FROM dba_tablespaces
    WHERE tablespace_name = p_tablespace_name;
    
    IF v_exists = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'El tablespace ' || p_tablespace_name || ' no existe');
    END IF;
    
    -- Construir sentencia
    v_sql := 'DROP TABLESPACE ' || p_tablespace_name;
    
    IF p_including_contents = 1 THEN
        v_sql := v_sql || ' INCLUDING CONTENTS AND DATAFILES';
    END IF;
    
    -- Ejecutar
    EXECUTE IMMEDIATE v_sql;
    
    DBMS_OUTPUT.PUT_LINE('Tablespace ' || p_tablespace_name || ' eliminado');
    
    -- Registrar
    BEGIN
        INSERT INTO app_audit_ops (module, operation, username, status, message)
        VALUES ('TABLESPACES', 'DROP', USER, 'SUCCESS', 
                'Tablespace ' || p_tablespace_name || ' eliminado');
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN NULL;
    END;
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error eliminando tablespace: ' || SQLERRM);
        RAISE;
END ts_drop_prc;
/

-- Verificación
SELECT 'Procedimiento ts_create_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento ts_extend_file_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento ts_add_file_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento ts_coalesce_prc creado' AS status FROM dual
UNION ALL
SELECT 'Procedimiento ts_drop_prc creado' AS status FROM dual;
