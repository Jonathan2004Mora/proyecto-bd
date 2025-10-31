-- ========================================
-- SCRIPT MAESTRO - MÓDULO TABLESPACES
-- Descripción: Ejecuta todos los scripts del módulo en orden
-- Autor: Sistema de Administración Oracle 21c XE
-- Fecha: 2025-10-31
-- ========================================

PROMPT ========================================
PROMPT INSTALACIÓN - MÓDULO TABLESPACES
PROMPT ========================================
PROMPT
PROMPT Conectado como: 
SELECT USER || '@' || SYS_CONTEXT('USERENV', 'DB_NAME') AS conexion FROM dual;
PROMPT
PROMPT Iniciando instalación del módulo...
PROMPT

-- Paso 1: Crear vistas
PROMPT [1/2] Creando vistas...
@@01_views.sql
PROMPT

-- Paso 2: Crear procedimientos
PROMPT [2/2] Creando procedimientos almacenados...
@@02_procedures.sql
PROMPT

-- Verificación final
PROMPT ========================================
PROMPT VERIFICACIÓN DE OBJETOS CREADOS
PROMPT ========================================

-- Verificar vistas
PROMPT
PROMPT Vistas creadas:
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type = 'VIEW'
AND object_name LIKE 'TS_%_VW'
ORDER BY object_name;

-- Verificar procedimientos
PROMPT
PROMPT Procedimientos creados:
SELECT object_name, object_type, status
FROM user_objects
WHERE object_type = 'PROCEDURE'
AND object_name LIKE 'TS_%_PRC'
ORDER BY object_name;

-- Verificar errores de compilación
PROMPT
PROMPT Verificando errores de compilación:
SELECT object_name, object_type, COUNT(*) AS num_errors
FROM user_errors
WHERE object_name LIKE 'TS_%'
GROUP BY object_name, object_type;

PROMPT
PROMPT ========================================
PROMPT INSTALACIÓN COMPLETADA
PROMPT ========================================
PROMPT
PROMPT Módulo: TABLESPACES
PROMPT Vistas: 2
PROMPT Procedimientos: 5
PROMPT
PROMPT Para ejecutar pruebas, ejecuta:
PROMPT   @03_tests.sql
PROMPT
PROMPT ========================================
