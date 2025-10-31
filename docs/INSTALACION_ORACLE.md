# 🗄️ Guía de Instalación - Base de Datos Oracle

## 📋 Prerrequisitos

- ✅ Oracle Database 21c XE instalado
- ✅ Servicio Oracle en ejecución
- ✅ SQL*Plus o SQL Developer disponible
- ✅ Usuario con privilegios DBA

---

## 🚀 Instalación Paso a Paso

### Paso 1: Conectar como SYSDBA

```powershell
sqlplus sys as sysdba
# Contraseña por defecto en XE suele ser la que configuraste en instalación
```

### Paso 2: Conectar al PDB (Pluggable Database)

```sql
-- Ver PDBs disponibles
SHOW PDBS;

-- Conectar al PDB
ALTER SESSION SET CONTAINER = XEPDB1;

-- Verificar conexión
SELECT SYS_CONTEXT('USERENV', 'CON_NAME') AS pdb_actual FROM dual;
```

### Paso 3: Crear Usuario de Trabajo

```sql
-- Crear usuario ADMIN_APP
CREATE USER ADMIN_APP IDENTIFIED BY "admin123"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA UNLIMITED ON USERS;

-- Otorgar privilegios básicos
GRANT CONNECT, RESOURCE TO ADMIN_APP;

-- Otorgar privilegios DBA (necesarios para administración)
GRANT DBA TO ADMIN_APP;

-- Privilegios específicos para el sistema
GRANT CREATE VIEW TO ADMIN_APP;
GRANT CREATE PROCEDURE TO ADMIN_APP;
GRANT CREATE JOB TO ADMIN_APP;
GRANT SELECT ANY DICTIONARY TO ADMIN_APP;
GRANT EXECUTE ON DBMS_SCHEDULER TO ADMIN_APP;
GRANT EXECUTE ON DBMS_DATAPUMP TO ADMIN_APP;
GRANT EXECUTE ON DBMS_STATS TO ADMIN_APP;

-- Verificar creación
SELECT username, account_status, default_tablespace 
FROM dba_users 
WHERE username = 'ADMIN_APP';
```

### Paso 4: Conectar como ADMIN_APP

```sql
-- Salir de la sesión actual
EXIT;
```

```powershell
# Conectar como el nuevo usuario
sqlplus ADMIN_APP/admin123@localhost:1521/XEPDB1
```

### Paso 5: Instalar Tabla de Auditoría (OBLIGATORIO)

```sql
-- Ejecutar desde la raíz del proyecto
@sql\00_audit_table.sql
```

Este script crea:
- ✅ Tabla `app_audit_ops`
- ✅ Vista `app_audit_log_vw`
- ✅ Procedimiento `app_log_operation`
- ✅ Procedimiento `app_purge_old_logs`

### Paso 6: Instalar Módulo de Tablespaces

```sql
-- Cambiar al directorio del módulo
@sql\tablespaces\run_all.sql
```

Verificar instalación:
```sql
-- Debe mostrar 2 vistas
SELECT object_name, status FROM user_objects 
WHERE object_name LIKE 'TS_%_VW';

-- Debe mostrar 5 procedimientos
SELECT object_name, status FROM user_objects 
WHERE object_name LIKE 'TS_%_PRC';

-- Probar una vista
SELECT * FROM ts_tablespace_usage_vw;
```

---

## ✅ Verificación de la Instalación

### Verificar Usuario y Privilegios

```sql
-- Ver privilegios del usuario
SELECT * FROM session_privs ORDER BY privilege;

-- Ver roles asignados
SELECT * FROM user_role_privs;

-- Ver tablespaces disponibles
SELECT tablespace_name FROM dba_tablespaces;
```

### Verificar Conexión desde Python

Desde PowerShell en el directorio del proyecto:

```powershell
# Activar entorno virtual
.\venv\Scripts\Activate.ps1

# Probar conexión
python test_connection.py
```

Deberías ver:
```
✅ ¡CONEXIÓN EXITOSA!
   Mensaje: Conexión exitosa a Oracle
   Datos: [{'test': 1}]
```

---

## 🧪 Pruebas Básicas

### Probar Módulo de Tablespaces

```sql
-- Ver uso actual de tablespaces
SELECT * FROM ts_tablespace_usage_vw;

-- Crear tablespace de prueba
BEGIN
    ts_create_prc(
        p_tablespace_name => 'TEST_TS',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\test_ts_01.dbf',
        p_size_mb         => 50
    );
END;
/

-- Verificar creación
SELECT * FROM ts_tablespace_usage_vw WHERE tablespace_name = 'TEST_TS';

-- Limpiar (opcional)
BEGIN
    ts_drop_prc('TEST_TS', 1);
END;
/
```

### Verificar Auditoría

```sql
-- Ver registros de auditoría
SELECT * FROM app_audit_log_vw;

-- Ver estadísticas
SELECT module, COUNT(*) as total_ops
FROM app_audit_ops
GROUP BY module
ORDER BY total_ops DESC;
```

---

## 🔧 Solución de Problemas

### Error: ORA-12514 (TNS:listener does not know of service)

**Causa:** El PDB no está abierto  
**Solución:**
```sql
-- Como SYSDBA
ALTER PLUGGABLE DATABASE XEPDB1 OPEN;

-- Configurar apertura automática
ALTER PLUGGABLE DATABASE XEPDB1 SAVE STATE;
```

### Error: ORA-01031 (insufficient privileges)

**Causa:** Usuario sin privilegios necesarios  
**Solución:** Ejecutar nuevamente el Paso 3 como SYSDBA

### Error: ORA-65096 (invalid common user or role name)

**Causa:** Intentando crear usuario en CDB en lugar de PDB  
**Solución:** Asegurarse de estar conectado al PDB con `ALTER SESSION SET CONTAINER`

### No se puede conectar desde Python

**Causa posible 1:** Oracle Instant Client no instalado  
**Solución:** Descargar e instalar Oracle Instant Client y agregarlo al PATH

**Causa posible 2:** Credenciales incorrectas en `.env`  
**Solución:** Verificar archivo `.env` con las credenciales correctas

---

## 📊 Estructura de Instalación Completa

```
Oracle 21c XE
└── XEPDB1 (PDB)
    └── Usuario: ADMIN_APP
        ├── Tabla: app_audit_ops
        ├── Vista: app_audit_log_vw
        ├── Procedimientos: app_log_operation, app_purge_old_logs
        └── Módulo Tablespaces
            ├── Vistas: ts_tablespace_usage_vw, ts_datafiles_vw
            └── Procedimientos: ts_create_prc, ts_extend_file_prc, 
                                ts_add_file_prc, ts_coalesce_prc, ts_drop_prc
```

---

## 🔄 Próximos Módulos (Instalación Similar)

Después de completar este módulo, instalarás en orden:

1. ✅ **Tablespaces** (COMPLETADO)
2. 🕒 **Tuning** - `@sql\tuning\run_all.sql`
3. 🕒 **Performance** - `@sql\performance\run_all.sql`
4. 🕒 **Auditoría** - `@sql\auditoria\run_all.sql`
5. 🕒 **Seguridad** - `@sql\seguridad\run_all.sql`
6. 🕒 **Respaldos** - `@sql\backup\run_all.sql`

---

## 📞 Contacto y Ayuda

Si encuentras problemas durante la instalación:

1. Verificar logs de Oracle: `$ORACLE_BASE/diag/rdbms/xe/XE/trace/alert_XE.log`
2. Revisar errores de compilación: `SELECT * FROM user_errors;`
3. Consultar documentación de Oracle 21c XE

---

**Estado actual:** ETAPA 1 completada (Backend SQL)  
**Siguiente:** Probar desde FastAPI o continuar con ETAPA 2 (Tuning)
