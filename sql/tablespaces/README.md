# 📦 Módulo de Tablespaces

## 📋 Descripción

Este módulo proporciona vistas y procedimientos almacenados para la administración completa de tablespaces en Oracle 21c XE.

---

## 📁 Archivos del Módulo

| Archivo | Descripción |
|---------|-------------|
| `01_views.sql` | Vistas para consultar uso y estado de tablespaces |
| `02_procedures.sql` | Procedimientos almacenados para operaciones CRUD |
| `03_tests.sql` | Script de pruebas automáticas |
| `run_all.sql` | Script maestro para instalar todo el módulo |
| `ejemplos.sql` | Ejemplos prácticos de uso |
| `cleanup.sql` | Elimina objetos del módulo (para reinstalación) |

---

## 🗄️ Objetos Creados

### Vistas (2)

1. **`ts_tablespace_usage_vw`**
   - Muestra uso de espacio por tablespace
   - Columnas: tablespace_name, total_mb, used_mb, free_mb, percent_used

2. **`ts_datafiles_vw`**
   - Información detallada de datafiles
   - Columnas: tablespace_name, file_name, size_mb, max_size_mb, autoextensible, status

### Procedimientos (5)

1. **`ts_create_prc`**
   - Crea un nuevo tablespace
   - Parámetros: nombre, ruta, tamaño, autoextensión, tamaño máximo

2. **`ts_extend_file_prc`**
   - Extiende un datafile existente
   - Parámetros: tablespace, datafile, nuevo tamaño

3. **`ts_add_file_prc`**
   - Agrega un datafile a un tablespace
   - Parámetros: tablespace, ruta, tamaño

4. **`ts_coalesce_prc`**
   - Consolida espacio libre fragmentado
   - Parámetros: nombre del tablespace

5. **`ts_drop_prc`**
   - Elimina un tablespace
   - Parámetros: nombre, incluir contenidos (0/1)

---

## 🚀 Instalación

### Opción 1: Desde SQL*Plus

```sql
-- Conectar como usuario con privilegios DBA
sqlplus ADMIN_APP/tu_contraseña@localhost:1521/XEPDB1

-- Ejecutar script maestro
@run_all.sql
```

### Opción 2: Desde SQL Developer

1. Abrir conexión como `ADMIN_APP`
2. Abrir y ejecutar `run_all.sql`
3. Verificar que todos los objetos se crearon correctamente

---

## ✅ Verificación

Después de la instalación, ejecuta:

```sql
-- Verificar vistas
SELECT object_name, status FROM user_objects 
WHERE object_name LIKE 'TS_%_VW';

-- Verificar procedimientos
SELECT object_name, status FROM user_objects 
WHERE object_name LIKE 'TS_%_PRC';

-- Probar vistas
SELECT * FROM ts_tablespace_usage_vw;
```

---

## 📖 Ejemplos de Uso

### Consultar uso de tablespaces
```sql
SELECT * FROM ts_tablespace_usage_vw
WHERE percent_used > 80;
```

### Crear tablespace
```sql
BEGIN
    ts_create_prc(
        p_tablespace_name => 'APP_DATA',
        p_datafile_path   => 'C:\oracle\oradata\XE\XEPDB1\app_data_01.dbf',
        p_size_mb         => 100,
        p_autoextend      => 1,
        p_max_size_mb     => 1000
    );
END;
/
```

### Extender tablespace
```sql
BEGIN
    ts_extend_file_prc(
        p_tablespace_name => 'APP_DATA',
        p_datafile_name   => 'C:\oracle\oradata\XE\XEPDB1\app_data_01.dbf',
        p_size_mb         => 500
    );
END;
/
```

Ver más ejemplos en `ejemplos.sql`.

---

## 🧪 Pruebas

Ejecutar suite de pruebas:

```sql
@03_tests.sql
```

Esto creará un tablespace de prueba `TEST_TS`, realizará operaciones y mostrará resultados.

---

## 🔧 Troubleshooting

### Error: ORA-01119 (error creating database file)
**Causa:** Ruta de archivo inválida o sin permisos  
**Solución:** Verificar que la ruta existe y Oracle tiene permisos de escritura

### Error: ORA-01109 (database not open)
**Causa:** Base de datos no está abierta  
**Solución:** `ALTER DATABASE OPEN;`

### Error: ORA-01031 (insufficient privileges)
**Causa:** Usuario sin privilegios DBA  
**Solución:** Otorgar privilegios necesarios al usuario

---

## 🗑️ Desinstalación

Para eliminar todos los objetos del módulo:

```sql
@cleanup.sql
```

---

## 📞 Integración con API

Los procedimientos se integran automáticamente con el router `/tablespaces` de FastAPI:

- `GET /tablespaces/list` → Usa `ts_tablespace_usage_vw`
- `POST /tablespaces/create` → Llama `ts_create_prc`
- `PUT /tablespaces/extend` → Llama `ts_extend_file_prc`
- `DELETE /tablespaces/{name}` → Llama `ts_drop_prc`

Ver documentación API en: http://localhost:8000/docs
