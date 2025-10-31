-- ========================================
-- LIMPIEZA - MÓDULO TABLESPACES
-- Descripción: Elimina todos los objetos del módulo
-- Uso: Para reinstalación limpia o desinstalación completa
-- ========================================

SET SERVEROUTPUT ON

PROMPT ========================================
PROMPT LIMPIEZA - MÓDULO TABLESPACES
PROMPT ========================================
PROMPT
PROMPT ADVERTENCIA: Este script eliminará todos los objetos
PROMPT del módulo de Tablespaces.
PROMPT
PROMPT Presiona Ctrl+C para cancelar o Enter para continuar...
PAUSE

-- Eliminar procedimientos
PROMPT
PROMPT Eliminando procedimientos...

DROP PROCEDURE ts_create_prc;
DROP PROCEDURE ts_extend_file_prc;
DROP PROCEDURE ts_add_file_prc;
DROP PROCEDURE ts_coalesce_prc;
DROP PROCEDURE ts_drop_prc;

PROMPT Procedimientos eliminados.

-- Eliminar vistas
PROMPT
PROMPT Eliminando vistas...

DROP VIEW ts_tablespace_usage_vw;
DROP VIEW ts_datafiles_vw;

PROMPT Vistas eliminadas.

-- Verificación
PROMPT
PROMPT ========================================
PROMPT VERIFICACIÓN
PROMPT ========================================

SELECT COUNT(*) AS objetos_restantes
FROM user_objects
WHERE object_name LIKE 'TS_%';

PROMPT
PROMPT ========================================
PROMPT LIMPIEZA COMPLETADA
PROMPT ========================================
PROMPT
PROMPT Si deseas reinstalar el módulo, ejecuta:
PROMPT   @run_all.sql
PROMPT
