-- ========================================
-- TABLA DE AUDITORÍA DE OPERACIONES
-- Descripción: Registra todas las operaciones realizadas en el sistema
-- Usado por: TODOS los módulos
-- ========================================

-- Crear tabla de auditoría
CREATE TABLE app_audit_ops (
    log_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    timestamp    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    module       VARCHAR2(50) NOT NULL,
    operation    VARCHAR2(100) NOT NULL,
    username     VARCHAR2(128) DEFAULT USER NOT NULL,
    status       VARCHAR2(20) DEFAULT 'SUCCESS' NOT NULL,
    message      VARCHAR2(4000),
    details      CLOB,
    CONSTRAINT chk_status CHECK (status IN ('SUCCESS', 'ERROR', 'WARNING'))
);

-- Crear índices para optimizar consultas
CREATE INDEX idx_audit_timestamp ON app_audit_ops(timestamp);
CREATE INDEX idx_audit_module ON app_audit_ops(module);
CREATE INDEX idx_audit_username ON app_audit_ops(username);
CREATE INDEX idx_audit_status ON app_audit_ops(status);

-- Comentarios
COMMENT ON TABLE app_audit_ops IS 'Registro de auditoría de operaciones del sistema';
COMMENT ON COLUMN app_audit_ops.log_id IS 'ID único autogenerado';
COMMENT ON COLUMN app_audit_ops.timestamp IS 'Fecha y hora de la operación';
COMMENT ON COLUMN app_audit_ops.module IS 'Módulo que realizó la operación (TABLESPACES, TUNING, etc.)';
COMMENT ON COLUMN app_audit_ops.operation IS 'Tipo de operación (CREATE, DROP, EXTEND, etc.)';
COMMENT ON COLUMN app_audit_ops.username IS 'Usuario que ejecutó la operación';
COMMENT ON COLUMN app_audit_ops.status IS 'Estado: SUCCESS, ERROR, WARNING';
COMMENT ON COLUMN app_audit_ops.message IS 'Mensaje descriptivo';
COMMENT ON COLUMN app_audit_ops.details IS 'Detalles adicionales en formato texto';

-- Crear vista para consultas comunes
CREATE OR REPLACE VIEW app_audit_log_vw AS
SELECT 
    log_id,
    TO_CHAR(timestamp, 'YYYY-MM-DD HH24:MI:SS') AS fecha_hora,
    module AS modulo,
    operation AS operacion,
    username AS usuario,
    status AS estado,
    message AS mensaje,
    SUBSTR(details, 1, 100) AS detalles_resumidos
FROM app_audit_ops
ORDER BY timestamp DESC;

COMMENT ON TABLE app_audit_log_vw IS 'Vista formateada del log de auditoría';

-- Crear procedimiento para insertar logs
CREATE OR REPLACE PROCEDURE app_log_operation (
    p_module    IN VARCHAR2,
    p_operation IN VARCHAR2,
    p_status    IN VARCHAR2 DEFAULT 'SUCCESS',
    p_message   IN VARCHAR2 DEFAULT NULL,
    p_details   IN CLOB DEFAULT NULL
)
AS
    PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    INSERT INTO app_audit_ops (module, operation, status, message, details)
    VALUES (p_module, p_operation, p_status, p_message, p_details);
    
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        -- Silenciar errores de logging para no interrumpir operaciones principales
        NULL;
END app_log_operation;
/

-- Procedimiento para limpiar logs antiguos
CREATE OR REPLACE PROCEDURE app_purge_old_logs (
    p_days_old IN NUMBER DEFAULT 30
)
AS
    v_deleted NUMBER;
BEGIN
    DELETE FROM app_audit_ops
    WHERE timestamp < SYSTIMESTAMP - INTERVAL '1' DAY * p_days_old;
    
    v_deleted := SQL%ROWCOUNT;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('Registros eliminados: ' || v_deleted);
    
    -- Registrar la limpieza
    app_log_operation(
        p_module    => 'SYSTEM',
        p_operation => 'PURGE_LOGS',
        p_status    => 'SUCCESS',
        p_message   => v_deleted || ' registros eliminados (>' || p_days_old || ' días)'
    );
    
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('Error purgando logs: ' || SQLERRM);
        RAISE;
END app_purge_old_logs;
/

-- Insertar registro inicial
BEGIN
    app_log_operation(
        p_module    => 'SYSTEM',
        p_operation => 'INIT',
        p_status    => 'SUCCESS',
        p_message   => 'Sistema de auditoría inicializado'
    );
END;
/

-- Verificación
PROMPT
PROMPT ========================================
PROMPT OBJETOS CREADOS:
PROMPT ========================================
SELECT 'Tabla: app_audit_ops' AS objeto FROM dual
UNION ALL
SELECT 'Vista: app_audit_log_vw' AS objeto FROM dual
UNION ALL
SELECT 'Procedimiento: app_log_operation' AS objeto FROM dual
UNION ALL
SELECT 'Procedimiento: app_purge_old_logs' AS objeto FROM dual;

PROMPT
PROMPT Verificando registro inicial:
SELECT * FROM app_audit_log_vw WHERE module = 'SYSTEM';

PROMPT
PROMPT ========================================
PROMPT INSTALACIÓN COMPLETADA
PROMPT ========================================
