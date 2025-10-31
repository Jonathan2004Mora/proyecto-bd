## 🧾 **CHECKLIST GENERAL — Sistema de Administración y Respaldos Oracle 21c XE**

📦 *Stack:* **Python (Flask/FastAPI) + HTML + Bootstrap + Oracle 21c XE + VS Code**

🎯 *Propósito:* Desarrollar una app web para administrar tablespaces, rendimiento, seguridad y respaldos con scripts SQL automatizados.

---

### ⚙️ ETAPA 0 — Configuración del entorno (60 min)

| Ítem | Descripción | Estado |
| --- | --- | --- |
| 🕒 | Instalar Oracle Database 21c XE y crear usuario de trabajo (`HR`, `ADMIN_APP`) | PENDIENTE USUARIO |
| 🕒 | Instalar Python 3.10+ y crear entorno virtual (`venv`) | PENDIENTE USUARIO |
| ✅ | Instalar dependencias: `fastapi`, `cx_Oracle`, `jinja2`, `pydantic` | requirements.txt CREADO |
| ✅ | Configurar conexión Oracle en `.env` (`DB_USER`, `DB_PASS`, `DB_DSN`) | .env.example CREADO |
| ✅ | Crear estructura de carpetas del proyecto: | COMPLETADO |

```
/app
  /templates
  /static
  /routes
/sql
  /tablespaces
  /tuning
  /performance
  /auditoria
  /seguridad
  /backup
/docs
``` | ✅ |
| ✅ | Configurar conexión en Python (`cx_Oracle.connect`) y probar `SELECT 1 FROM dual` | database.py + test_connection.py |
| ✅ | Crear archivo `config.py` con variables globales | app/config.py COMPLETADO |
| ✅ | Iniciar repositorio Git y crear `.gitignore` | .gitignore CREADO |

---

### 🧱 ETAPA 1 — Módulo: Administración de Tablespaces (90 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ✅ | Crear vistas SQL: `ts_tablespace_usage_vw`, `ts_datafiles_vw` | COMPLETADO |
| ✅ | Crear procedimientos: `ts_create_prc`, `ts_extend_file_prc`, `ts_add_file_prc`, `ts_coalesce_prc`, `ts_drop_prc` | COMPLETADO |
| ✅ | Crear endpoint Flask `/tablespaces` con rutas: `GET /list`, `POST /create`, `PUT /extend`, `DELETE /drop` | COMPLETADO (FastAPI) |
| 🕒 | Crear plantilla HTML `tablespaces.html` con tabla Bootstrap y botones CRUD | PENDIENTE |
| 🕒 | Implementar barra de progreso o badges con uso (%) de espacio libre | PENDIENTE |
| 🕒 | Validar mensajes de éxito/error y registrar operaciones en `app_audit_ops` | PENDIENTE (tabla no creada) |
| 🕒 | Probar creación, ampliación y eliminación de tablespaces desde la interfaz | PENDIENTE |

---

### 🚀 ETAPA 2 — Módulo: Tunning de Consultas (80 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear vistas SQL: `tun_plan_vw`, `tun_sql_slow_vw` |  |
| ☐ | Crear procedimientos: `tun_explain_prc`, `tun_index_ops_prc`, `tun_gather_stats_prc`, `tun_benchmark_prc` |  |
| ☐ | Endpoint `/tuning`: ejecutar consulta, mostrar plan, sugerir índice |  |
| ☐ | HTML `tuning.html`: textarea + botón “Explain Plan” + tabla de resultados |  |
| ☐ | Mostrar plan jerárquico (indentación Bootstrap) y tiempos de ejecución |  |
| ☐ | Registrar métricas en tabla `app_perf_samples` |  |
| ☐ | Validar planes antes/después de crear índice |  |

---

### 📈 ETAPA 3 — Módulo: Performance General (70 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear vistas SQL: `perf_sessions_vw`, `perf_locks_vw`, `perf_sql_top_vw`, `perf_sysstats_vw` |  |
| ☐ | Crear procedimiento `perf_sample_prc` y job `perf_sample_job` |  |
| ☐ | Endpoint `/performance`: mostrar dashboard en tiempo real |  |
| ☐ | HTML `performance.html`: tarjetas Bootstrap con métricas (CPU, sesiones, locks, SQL lentas) |  |
| ☐ | Implementar actualización AJAX (cada 10 s) |  |
| ☐ | Validar rendimiento de consultas y refresco visual |  |

---

### 📝 ETAPA 4 — Módulo: Auditoría (60 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear vistas SQL: `aud_status_vw`, `aud_events_vw` |  |
| ☐ | Crear procedimientos: `aud_enable_prc`, `aud_rule_prc` |  |
| ☐ | Endpoint `/audit`: activar/desactivar auditoría y listar registros |  |
| ☐ | HTML `audit.html`: toggle switch + tabla con eventos (usuario, acción, fecha) |  |
| ☐ | Probar auditoría de `CONNECT`, `SESSION`, `INSERT/UPDATE/DELETE` |  |
| ☐ | Confirmar registro en `DBA_AUDIT_TRAIL` y en `app_audit_ops` |  |

---

### 👤 ETAPA 5 — Módulo: Seguridad de Usuarios y Roles (80 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear vistas SQL: `sec_users_vw`, `sec_roles_vw`, `sec_grants_made_vw` |  |
| ☐ | Crear procedimientos: `sec_user_prc`, `sec_role_prc`, `sec_grant_prc`, `sec_grant_role_prc` |  |
| ☐ | Endpoint `/security`: crear usuario, asignar roles y permisos |  |
| ☐ | HTML `security.html`: formulario + tabla Bootstrap con usuarios y roles |  |
| ☐ | Validar creación, asignación y revocación desde UI |  |
| ☐ | Confirmar bitácora en `app_audit_ops` |  |

---

### 💾 ETAPA 6 — Módulo: Respaldos y Recuperación (100 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear vistas SQL: `bkp_directories_vw`, `bkp_files_vw` |  |
| ☐ | Crear procedimientos: `bkp_directory_prc`, `bkp_export_prc`, `bkp_import_prc`, `bkp_purge_prc` |  |
| ☐ | Endpoint `/backups`: crear directorio, exportar, importar y limpiar |  |
| ☐ | HTML `backups.html`:
   ▫ Select para tipo de respaldo (tabla/schema/full)
   ▫ Tabla con archivos `.dmp` + acciones “Restaurar” / “Eliminar” |  |
| ☐ | Validar exportación/importación con logs generados correctamente |  |
| ☐ | Confirmar permisos de directorio `RESPALDO` para usuario activo |  |
| ☐ | Registrar cada operación en `app_audit_ops` |  |

---

### 🔄 ETAPA 7 — Logging y Automatización (60 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear tabla `app_audit_ops` para registrar operaciones (fecha, usuario, acción, resultado) |  |
| ☐ | Implementar job `perf_sample_job` y `bkp_nightly_job` con `DBMS_SCHEDULER` |  |
| ☐ | Endpoint `/logs`: mostrar registros del sistema |  |
| ☐ | HTML `logs.html`: tabla Bootstrap + filtros por fecha/módulo |  |
| ☐ | Verificar que todas las operaciones CRUD se registren |  |

---

### 🖥️ ETAPA 8 — Interfaz y Navegación (45 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Crear layout principal `base.html` con barra de navegación (Bootstrap) |  |
| ☐ | Incluir rutas de menú: Tablespaces, Tuning, Performance, Auditoría, Seguridad, Respaldos |  |
| ☐ | Integrar `Flask Blueprints` o routers en FastAPI |  |
| ☐ | Añadir alertas (`flash messages`) para resultados de acciones |  |
| ☐ | Aplicar tema Bootstrap coherente (ej. `flatly`, `darkly`, o `cosmo`) |  |
| ☐ | Revisar responsividad y coherencia visual |  |

---

### ✅ ETAPA 9 — Verificación Final (60 min)
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Test funcional completo de cada módulo (create, read, update, delete) |  |
| ☐ | Validar conexión Oracle estable y manejo de errores (`try/except`) |  |
| ☐ | Validar logs completos en `app_audit_ops` |  |
| ☐ | Probar respaldos y restauraciones de esquema HR |  |
| ☐ | Verificar rendimiento general (tiempos de carga UI, consultas, jobs) |  |
| ☐ | Pruebas de permisos (usuario sin SYSDBA) correctas |  |
| ☐ | Documentación y screenshots actualizados en `/docs` |  |

---

### 🧰 CHECKLIST GLOBAL DE CALIDAD
| Ítem | Descripción | Estado |
|------|--------------|--------|
| ☐ | Todos los endpoints (`/tablespaces`, `/tuning`, `/performance`, `/audit`, `/security`, `/backups`) funcionales |  |
| ☐ | Interfaz responsive y coherente con Bootstrap |  |
| ☐ | Base de datos con vistas y procedimientos compilados sin error |  |
| ☐ | Jobs activos (`perf_sample_job`, `bkp_nightly_job`) |  |
| ☐ | Auditoría activada y registrando correctamente |  |
| ☐ | Archivos `.env`, `.gitignore` y configuración segura |  |
| ☐ | Repositorio versionado y deployable (Railway / local / intranet) |  |

---

```

---

### ⚙️ ETAPA 0 — Preparación de Entorno

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Oracle 21c XE instalado y servicio activo |  |
| ☐ | Usuario de trabajo con privilegios DBA básicos (`SELECT DBA_*`, `CREATE VIEW/PROCEDURE`) |  |
| ☐ | Conexión configurada en VS Code (SQLTools o SQLcl) |  |
| ☐ | Estructura de carpetas `/sql/...` creada según convención |  |
| ☐ | Archivo README y `.env` configurados |  |
| ☐ | Repositorio inicializado en Git y `.gitignore` activo |  |

---

### 🧱 ETAPA 1 — Administración de Tablespaces

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Vista `ts_tablespace_usage_vw` creada y funcional |  |
| ☐ | Vista `ts_datafiles_vw` creada y funcional |  |
| ☐ | Procedimiento `ts_create_prc` probado con creación exitosa |  |
| ☐ | Procedimiento `ts_extend_file_prc` probado |  |
| ☐ | Procedimiento `ts_add_file_prc` probado |  |
| ☐ | Procedimiento `ts_coalesce_prc` probado |  |
| ☐ | Procedimiento `ts_drop_prc` probado con validación de existencia |  |
| ☐ | Script de porcentaje ocupado/libre genera resultados correctos |  |
| ☐ | Acciones registradas en `app_audit_ops` |  |

---

### 🚀 ETAPA 2 — Tunning de Consultas

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Vista `tun_plan_vw` con formato jerárquico creada |  |
| ☐ | Vista `tun_sql_slow_vw` lista consultas lentas correctamente |  |
| ☐ | Procedimiento `tun_explain_prc` genera plan de ejecución válido |  |
| ☐ | Procedimiento `tun_index_ops_prc` (CREATE/REBUILD/ANALYZE) probado |  |
| ☐ | Procedimiento `tun_gather_stats_prc` actualiza estadísticas |  |
| ☐ | Procedimiento `tun_benchmark_prc` mide tiempo de ejecución |  |
| ☐ | Planes y tiempos visibles desde la app o consola |  |
| ☐ | Acciones registradas en `app_audit_ops` |  |

---

### 📈 ETAPA 3 — Performance General

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Vistas `perf_sessions_vw`, `perf_process_vw`, `perf_locks_vw` creadas |  |
| ☐ | Vista `perf_sysstats_vw` muestra métricas globales |  |
| ☐ | Vista `perf_sql_top_vw` muestra SQL lentas |  |
| ☐ | Procedimiento `perf_sample_prc` inserta snapshot correctamente |  |
| ☐ | Job `perf_sample_job` programado con DBMS_SCHEDULER |  |
| ☐ | Resultados almacenados en tabla `app_perf_samples` |  |
| ☐ | Dashboard o reporte genera métricas en tiempo real |  |

---

### 📝 ETAPA 4 — Auditoría

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Vista `aud_status_vw` muestra estado actual de auditoría |  |
| ☐ | Procedimiento `aud_enable_prc` activa `audit_trail=DB` |  |
| ☐ | Reinicio de base tras cambio de parámetro audit_trail realizado |  |
| ☐ | Procedimiento `aud_rule_prc` ejecuta reglas (CONNECT, SESSION, DML) |  |
| ☐ | Vista `aud_events_vw` lista registros de `DBA_AUDIT_TRAIL` |  |
| ☐ | Auditoría registra acciones de login/logout |  |
| ☐ | Cambios registrados en `app_audit_ops` |  |

---

### 👤 ETAPA 5 — Seguridad de Usuarios y Roles

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Vista `sec_users_vw` lista usuarios activos |  |
| ☐ | Vista `sec_roles_vw` lista roles existentes |  |
| ☐ | Vista `sec_grants_made_vw` lista permisos por objeto |  |
| ☐ | Procedimiento `sec_user_prc` (CREATE/ALTER/DROP) probado |  |
| ☐ | Procedimiento `sec_role_prc` probado |  |
| ☐ | Procedimiento `sec_grant_prc` (GRANT/REVOKE) probado |  |
| ☐ | Procedimiento `sec_grant_role_prc` probado |  |
| ☐ | Validaciones previas y bitácora de cambios funcionando |  |

---

### 💾 ETAPA 6 — Respaldos y Recuperación

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Procedimiento `bkp_directory_prc` crea directorios y permisos |  |
| ☐ | Vista `bkp_directories_vw` lista rutas y permisos |  |
| ☐ | Procedimiento `bkp_export_prc` ejecuta EXPDP correctamente |  |
| ☐ | Procedimiento `bkp_import_prc` ejecuta IMPDP correctamente |  |
| ☐ | Vista `bkp_files_vw` muestra dumps/logs |  |
| ☐ | Procedimiento `bkp_purge_prc` elimina respaldos antiguos |  |
| ☐ | Operaciones registradas en `app_audit_ops` |  |
| ☐ | Validación de recuperación (tabla/schema/full) exitosa |  |

---

### 🔄 ETAPA 7 — Orquestación y Logging

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Tabla `app_audit_ops` creada y llenándose correctamente |  |
| ☐ | Job `bkp_nightly_job` programado |  |
| ☐ | Job `perf_sample_job` activo y corriendo sin errores |  |
| ☐ | Política de retención (7 días o más) implementada |  |
| ☐ | Opcional: `app_notify_prc` configurado para alertas |  |

---

### 🖥️ ETAPA 8 — Ejecución desde VS Code

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Scripts maestros `run_*.sql` creados por módulo |  |
| ☐ | Snippets configurados para llamadas a `*_prc` |  |
| ☐ | Archivo `tasks.json` con tareas predefinidas (crear TS, exportar DB, etc.) |  |
| ☐ | Manual rápido en `/docs` con ejemplos de ejecución |  |

---

### ✅ ETAPA 9 — Verificación y Pruebas Finales

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Prueba completa del flujo de Tablespaces (create → coalesce → drop) |  |
| ☐ | Prueba de Tuning (EXPLAIN + índice + mejora plan) |  |
| ☐ | Prueba de Performance (sesiones, locks, top SQL) |  |
| ☐ | Prueba de Auditoría (logins, sesiones, DML) |  |
| ☐ | Prueba de Seguridad (crear usuario, asignar/revocar rol) |  |
| ☐ | Prueba de Backup/Restore (tabla y schema) |  |
| ☐ | Validación de logs en `app_audit_ops` |  |
| ☐ | Limpieza de objetos de prueba |  |
| ☐ | Documentación y screenshots finales completados |  |

---

### 📋 **Checklist final de calidad**

| Ítem | Descripción | Estado |
| --- | --- | --- |
| ☐ | Todas las vistas y procedimientos compilados sin errores |  |
| ☐ | Jobs ejecutan correctamente y sin fallas en scheduler |  |
| ☐ | Auditoría registra todas las operaciones críticas |  |
| ☐ | Carpeta `/docs` actualizada con ejemplos y manuales |  |
| ☐ | Repositorio Git actualizado y versionado |  |
| ☐ | Pruebas realizadas en DEV y TEST antes de producción |  |