# Módulo TUNING - Optimización de Consultas y Rendimiento

## 📋 Descripción

El módulo **TUNING** proporciona herramientas avanzadas para optimizar consultas SQL, gestionar índices y analizar el rendimiento de la base de datos Oracle. Incluye funcionalidades para generar planes de ejecución, identificar consultas lentas, administrar índices y ejecutar benchmarks.

## 🎯 Funcionalidades Principales

### 1. Análisis de Planes de Ejecución
- Generación automática de planes de ejecución mediante `EXPLAIN PLAN`
- Visualización detallada de operaciones, costos y cardinalidad
- Almacenamiento persistente para comparación histórica

### 2. Identificación de Consultas Lentas
- Monitoreo de consultas con mayor tiempo de ejecución
- Métricas de buffer gets, disk reads y ejecuciones
- Detección de consultas problemáticas en tiempo real

### 3. Gestión de Índices
- Creación, reconstrucción y eliminación de índices
- Monitoreo del estado y fragmentación
- Análisis de clustering factor y eficiencia

### 4. Actualización de Estadísticas
- Recolección de estadísticas a nivel de tabla o schema completo
- Identificación de tablas con estadísticas desactualizadas
- Optimización del optimizador de consultas

### 5. Benchmarking
- Ejecución de pruebas de rendimiento con múltiples iteraciones
- Medición precisa de tiempos de ejecución
- Comparación antes/después de optimizaciones

## 📦 Componentes

### Vistas (01_views.sql)

| Vista | Descripción |
|-------|-------------|
| `tun_plan_vw` | Planes de ejecución con detalles de operaciones y costos |
| `tun_sql_slow_vw` | Top 100 consultas más lentas del sistema |
| `tun_indexes_vw` | Información completa de índices (estado, fragmentación, columnas) |
| `tun_tables_no_stats_vw` | Tablas con estadísticas desactualizadas o inexistentes |

### Procedimientos (02_procedures.sql)

| Procedimiento | Parámetros | Descripción |
|---------------|------------|-------------|
| `tun_explain_prc` | `p_sql_query`, `p_statement_id` | Genera plan de ejecución para una consulta |
| `tun_index_ops_prc` | `p_operation`, `p_schema`, `p_table`, `p_index`, `p_columns` | Gestiona índices (CREATE/REBUILD/DROP) |
| `tun_gather_stats_prc` | `p_schema`, `p_table` | Actualiza estadísticas de tablas |
| `tun_benchmark_prc` | `p_sql_query`, `p_iterations` | Ejecuta benchmark de rendimiento |

## 🚀 Instalación

### Instalación Completa

```sql
-- Ejecutar desde SQL*Plus o SQL Developer
@sql/tuning/run_all.sql
```

Este script ejecuta en orden:
1. Creación de vistas
2. Creación de procedimientos
3. Pruebas de validación

### Instalación Manual

```sql
@sql/tuning/01_views.sql
@sql/tuning/02_procedures.sql
@sql/tuning/03_tests.sql
```

## 📖 Ejemplos de Uso

### Analizar Consulta Lenta

```sql
-- 1. Identificar consultas problemáticas
SELECT sql_id, SUBSTR(sql_text, 1, 100), elapsed_seconds
FROM tun_sql_slow_vw
WHERE ROWNUM <= 10;

-- 2. Generar plan de ejecución
BEGIN
    tun_explain_prc(
        p_sql_query   => 'SELECT * FROM employees WHERE salary > 5000',
        p_statement_id => 'ANALYSIS_001'
    );
END;
/

-- 3. Revisar el plan
SELECT id, operation_detail, object_name, cost
FROM tun_plan_vw
WHERE statement_id = 'ANALYSIS_001';
```

### Gestionar Índices

```sql
-- Ver índices existentes
SELECT index_name, table_name, uniqueness, status
FROM tun_indexes_vw
WHERE table_name = 'EMPLOYEES';

-- Crear índice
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

-- Reconstruir índice fragmentado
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
```

### Actualizar Estadísticas

```sql
-- Ver tablas que necesitan actualización
SELECT table_name, last_analyzed, stats_status
FROM tun_tables_no_stats_vw
WHERE stats_status IN ('NUNCA', 'ANTIGUA (>30 dias)');

-- Actualizar estadísticas de una tabla
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    tun_gather_stats_prc(v_schema, 'EMPLOYEES');
END;
/

-- Actualizar todas las tablas del schema
DECLARE
    v_schema VARCHAR2(30);
BEGIN
    SELECT USER INTO v_schema FROM dual;
    tun_gather_stats_prc(v_schema, NULL);
END;
/
```

### Ejecutar Benchmark

```sql
-- Medir rendimiento de una consulta
BEGIN
    tun_benchmark_prc(
        p_sql_query  => 'SELECT * FROM employees WHERE salary > 5000',
        p_iterations => 20
    );
END;
/

-- Comparar antes y después de crear índice
-- (Revisa los logs en app_audit_ops para ver resultados)
SELECT operation, timestamp, details
FROM app_audit_log_vw
WHERE module = 'TUNING'
  AND operation = 'BENCHMARK'
ORDER BY timestamp DESC;
```

## 🔧 Workflow de Optimización Completo

1. **Identificar problema**:
   ```sql
   SELECT * FROM tun_sql_slow_vw WHERE ROWNUM <= 5;
   ```

2. **Generar plan**:
   ```sql
   BEGIN
       tun_explain_prc('TU_CONSULTA', 'PLAN_001');
   END;
   /
   ```

3. **Analizar plan**:
   ```sql
   SELECT * FROM tun_plan_vw WHERE statement_id = 'PLAN_001';
   ```

4. **Crear índice** (si es necesario):
   ```sql
   BEGIN
       tun_index_ops_prc('CREATE', 'SCHEMA', 'TABLA', 'INDICE', 'COLUMNAS');
   END;
   /
   ```

5. **Actualizar estadísticas**:
   ```sql
   BEGIN
       tun_gather_stats_prc('SCHEMA', 'TABLA');
   END;
   /
   ```

6. **Validar mejora**:
   ```sql
   BEGIN
       tun_benchmark_prc('TU_CONSULTA', 15);
   END;
   /
   ```

## 📊 Vistas del Sistema Utilizadas

El módulo consulta las siguientes vistas del sistema:
- `PLAN_TABLE`: Almacenamiento de planes de ejecución
- `V$SQL`: Consultas en cache de la SGA
- `DBA_INDEXES` / `ALL_INDEXES`: Información de índices
- `DBA_IND_COLUMNS` / `ALL_IND_COLUMNS`: Columnas de índices
- `DBA_TABLES` / `ALL_TABLES`: Metadatos de tablas
- `DBA_TAB_STATISTICS`: Estadísticas de tablas

## ⚠️ Permisos Requeridos

```sql
-- El usuario debe tener:
GRANT SELECT ON V$SQL TO usuario;
GRANT SELECT ON DBA_INDEXES TO usuario;
GRANT SELECT ON DBA_IND_COLUMNS TO usuario;
GRANT SELECT ON DBA_TABLES TO usuario;
GRANT SELECT ON DBA_TAB_STATISTICS TO usuario;

-- O bien, rol DBA
GRANT DBA TO usuario;
```

## 🧪 Pruebas

Ejecutar suite completa de pruebas:

```sql
@sql/tuning/03_tests.sql
```

Las pruebas validan:
- ✅ Creación de vistas
- ✅ Generación de planes de ejecución
- ✅ Operaciones con índices
- ✅ Actualización de estadísticas
- ✅ Ejecución de benchmarks
- ✅ Auditoría de operaciones

## 🧹 Desinstalación

Para eliminar completamente el módulo:

```sql
@sql/tuning/cleanup.sql
```

Este script elimina:
- 4 procedimientos
- 4 vistas
- Planes de ejecución de prueba

**NOTA**: La tabla `APP_AUDIT_OPS` no se elimina ya que es compartida por todos los módulos.

## 📝 Registro de Auditoría

Todas las operaciones se registran en `app_audit_ops`:

```sql
SELECT operation, module, details, timestamp
FROM app_audit_log_vw
WHERE module = 'TUNING'
ORDER BY timestamp DESC;
```

## 🔗 Integración con FastAPI

Este módulo se integra con FastAPI mediante el router `app/routes/tuning.py`:

### Endpoints Disponibles

- `POST /tuning/explain` - Generar plan de ejecución
- `GET /tuning/slow-queries` - Listar consultas lentas
- `POST /tuning/index/create` - Crear índice
- `POST /tuning/index/rebuild` - Reconstruir índice
- `POST /tuning/index/drop` - Eliminar índice
- `GET /tuning/indexes/{schema}` - Listar índices de un schema
- `POST /tuning/stats/gather` - Actualizar estadísticas
- `GET /tuning/stats/stale` - Tablas con estadísticas antiguas
- `POST /tuning/benchmark` - Ejecutar benchmark

## 📚 Recursos Adicionales

Para más ejemplos, consulta:
```sql
@sql/tuning/ejemplos.sql
```

## 🤝 Soporte

Para problemas o consultas:
1. Revisar logs de auditoría: `SELECT * FROM app_audit_log_vw WHERE module = 'TUNING'`
2. Ejecutar pruebas: `@sql/tuning/03_tests.sql`
3. Revisar permisos del usuario
4. Verificar conectividad con vistas del sistema

---

**Versión**: 1.0  
**Última actualización**: 2025  
**Parte de**: Sistema de Administración Oracle 21c XE
