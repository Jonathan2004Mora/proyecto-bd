# 🚀 Guía de Instalación y Configuración

## ✅ Requisitos Previos

### 1. Oracle Database 21c XE
- Descargar e instalar desde: https://www.oracle.com/database/technologies/xe-downloads.html
- Verificar que el servicio esté corriendo
- Tener acceso a SQL*Plus o SQL Developer

### 2. Python 3.10+
Verificar instalación:
```powershell
python --version
```

### 3. Cliente Oracle Instant Client (para cx_Oracle)
- Descargar desde: https://www.oracle.com/database/technologies/instant-client/downloads.html
- Agregar al PATH del sistema

---

## 📦 Instalación del Proyecto

### Paso 1: Crear Entorno Virtual

```powershell
# Crear entorno virtual
python -m venv venv

# Activar (PowerShell)
.\venv\Scripts\Activate.ps1

# Activar (CMD)
.\venv\Scripts\activate.bat
```

### Paso 2: Instalar Dependencias

```powershell
pip install --upgrade pip
pip install -r requirements.txt
```

### Paso 3: Configurar Variables de Entorno

1. Copiar el archivo de ejemplo:
```powershell
Copy-Item .env.example .env
```

2. Editar `.env` con tus credenciales:
```ini
DB_USER=HR
DB_PASS=tu_contraseña
DB_DSN=localhost:1521/XEPDB1
```

### Paso 4: Crear Usuario Oracle (si no existe)

Conectarse como SYSDBA y ejecutar:
```sql
-- Conectar como SYSDBA
sqlplus sys as sysdba

-- Conectar al PDB
ALTER SESSION SET CONTAINER = XEPDB1;

-- Crear usuario de trabajo
CREATE USER ADMIN_APP IDENTIFIED BY "tu_contraseña"
  DEFAULT TABLESPACE USERS
  TEMPORARY TABLESPACE TEMP
  QUOTA UNLIMITED ON USERS;

-- Otorgar privilegios necesarios
GRANT CONNECT, RESOURCE, DBA TO ADMIN_APP;
GRANT CREATE VIEW TO ADMIN_APP;
GRANT CREATE PROCEDURE TO ADMIN_APP;
GRANT CREATE JOB TO ADMIN_APP;
GRANT SELECT ANY DICTIONARY TO ADMIN_APP;
GRANT EXECUTE ON DBMS_SCHEDULER TO ADMIN_APP;
GRANT EXECUTE ON DBMS_DATAPUMP TO ADMIN_APP;

-- Verificar
SELECT username, account_status FROM dba_users WHERE username = 'ADMIN_APP';
```

---

## 🧪 Probar Conexión

### Opción 1: Desde Python

```powershell
python -c "from app.database import test_connection; print(test_connection())"
```

### Opción 2: Crear script de prueba

Crear `test_connection.py`:
```python
from app.database import test_connection

result = test_connection()
print(f"✅ Conexión: {result['message']}")
print(f"📊 Resultado: {result}")
```

Ejecutar:
```powershell
python test_connection.py
```

---

## ▶️ Ejecutar la Aplicación

### Desarrollo (con auto-reload)

```powershell
python main.py
```

O usando uvicorn directamente:
```powershell
uvicorn main:app --reload --host 0.0.0.0 --port 8000
```

### Acceder a la aplicación

- **Página principal:** http://localhost:8000
- **Documentación API (Swagger):** http://localhost:8000/docs
- **Documentación API (ReDoc):** http://localhost:8000/redoc
- **Health Check:** http://localhost:8000/health

---

## 🗄️ Crear Objetos de Base de Datos

Antes de usar la aplicación completamente, debes ejecutar los scripts SQL:

### ETAPA 1 - Tablespaces
```powershell
# Los scripts estarán en /sql/tablespaces/
sqlplus ADMIN_APP/tu_contraseña@localhost:1521/XEPDB1 @sql/tablespaces/views.sql
sqlplus ADMIN_APP/tu_contraseña@localhost:1521/XEPDB1 @sql/tablespaces/procedures.sql
```

### Orden de ejecución (por etapas):
1. `/sql/tablespaces/` - Vistas y procedimientos de tablespaces
2. `/sql/tuning/` - Vistas y procedimientos de tuning
3. `/sql/performance/` - Vistas, procedimientos y jobs de performance
4. `/sql/auditoria/` - Configuración de auditoría
5. `/sql/seguridad/` - Procedimientos de seguridad
6. `/sql/backup/` - Procedimientos de backup/restore

---

## 🛠️ Solución de Problemas

### Error: "cx_Oracle.DatabaseError: DPI-1047"
**Causa:** Oracle Instant Client no encontrado  
**Solución:** Agregar la ruta de Instant Client al PATH

### Error: "ORA-01017: invalid username/password"
**Causa:** Credenciales incorrectas en `.env`  
**Solución:** Verificar usuario y contraseña

### Error: "ORA-12154: TNS:could not resolve the connect identifier"
**Causa:** DSN incorrecto  
**Solución:** Verificar que el formato sea `localhost:1521/XEPDB1`

### Error: Módulos no encontrados
**Causa:** Entorno virtual no activado  
**Solución:** Activar venv y reinstalar dependencias

---

## 📚 Próximos Pasos

1. ✅ Instalar dependencias
2. ✅ Configurar `.env`
3. ✅ Probar conexión Oracle
4. 🕒 Crear objetos SQL (vistas y procedimientos)
5. 🕒 Ejecutar aplicación
6. 🕒 Probar endpoints desde `/docs`

**Consulta `plan.md` para ver el roadmap completo del proyecto.**
