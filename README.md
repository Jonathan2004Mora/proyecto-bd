# 🗄️ Sistema de Administración Oracle 21c XE

> **Sistema web integral** para administración, tuning, monitoreo de rendimiento, auditoría, seguridad y respaldos automatizados en Oracle Database 21c XE.

---

## 📋 Descripción

Aplicación web desarrollada con **Python (Flask/FastAPI)** + **Bootstrap** que permite gestionar de forma visual y automatizada los principales aspectos operativos de una base de datos Oracle:

- ✅ **Administración de Tablespaces** (crear, extender, eliminar, monitorear uso)
- ✅ **Tuning de Consultas** (planes de ejecución, análisis de índices, benchmarks)
- ✅ **Monitoreo de Performance** (sesiones, locks, SQL lentas, métricas del sistema)
- ✅ **Auditoría** (activación, reglas, consulta de eventos)
- ✅ **Seguridad** (gestión de usuarios, roles y permisos)
- ✅ **Respaldos y Recuperación** (EXPDP/IMPDP automatizados, programación nocturna)

---

## 🛠️ Stack Tecnológico

| Componente | Tecnología |
|------------|------------|
| **Base de Datos** | Oracle Database 21c XE |
| **Backend** | Python 3.10+ (Flask o FastAPI) |
| **Frontend** | HTML5 + Bootstrap 5 + Jinja2 |
| **Conexión DB** | cx_Oracle |
| **Automatización** | DBMS_SCHEDULER (Oracle Jobs) |
| **IDE** | Visual Studio Code |
| **Control de versiones** | Git |

---

## 📂 Estructura del Proyecto

```
proyecto-final-bd/
├── app/
│   ├── templates/          # Plantillas HTML (Jinja2)
│   ├── static/             # CSS, JS, imágenes
│   ├── routes/             # Blueprints/Routers por módulo
│   └── config.py           # Configuración global
├── sql/
│   ├── tablespaces/        # Scripts SQL de administración de tablespaces
│   ├── tuning/             # Scripts de tuning y optimización
│   ├── performance/        # Scripts de monitoreo de rendimiento
│   ├── auditoria/          # Scripts de auditoría
│   ├── seguridad/          # Scripts de usuarios, roles y permisos
│   └── backup/             # Scripts de respaldos y recuperación
├── docs/                   # Documentación, manuales y screenshots
├── .env                    # Variables de entorno (DB_USER, DB_PASS, DB_DSN)
├── .gitignore
├── plan.md                 # Checklist y roadmap del proyecto
├── progreso.md             # Registro de avance y decisiones técnicas
└── README.md               # Este archivo
```

---

## 🚀 Instalación y Configuración

### 1. Requisitos Previos

- Oracle Database 21c XE instalado y en ejecución
- Python 3.10 o superior
- Usuario Oracle con privilegios DBA (`HR`, `ADMIN_APP`, etc.)

### 2. Configurar Entorno Virtual

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

### 3. Configurar Variables de Entorno

Crear archivo `.env` en la raíz del proyecto:

```ini
DB_USER=tu_usuario
DB_PASS=tu_contraseña
DB_DSN=localhost:1521/XEPDB1
```

### 4. Ejecutar la Aplicación

```powershell
python main.py
```

O usando uvicorn directamente:
```powershell
uvicorn main:app --reload
```

Acceder desde el navegador: `http://localhost:8000`

---

## 📖 Módulos Funcionales

### 1. 🧱 Tablespaces
- Ver uso de espacio (%)
- Crear tablespaces
- Extender datafiles
- Agregar datafiles
- Consolidar espacio (coalesce)
- Eliminar tablespaces

### 2. 🚀 Tuning
- Explicar plan de ejecución
- Identificar consultas lentas
- Crear/Reconstruir índices
- Actualizar estadísticas
- Ejecutar benchmarks

### 3. 📈 Performance
- Dashboard en tiempo real
- Sesiones activas
- Locks detectados
- Top SQL (consultas más costosas)
- Métricas del sistema

### 4. 📝 Auditoría
- Activar/Desactivar auditoría
- Configurar reglas (CONNECT, SESSION, DML)
- Consultar eventos auditados

### 5. 👤 Seguridad
- Gestión de usuarios (crear, modificar, eliminar)
- Gestión de roles
- Asignación de permisos (GRANT/REVOKE)

### 6. 💾 Respaldos
- Exportación (tabla, schema, full)
- Importación
- Programación nocturna
- Limpieza de respaldos antiguos

---

## 📊 Estado del Proyecto

Ver archivo `progreso.md` para el registro detallado de avance.

Ver archivo `plan.md` para el checklist completo de tareas.

---

## 👥 Autor

Proyecto desarrollado como parte del curso de **Administración de Bases de Datos Oracle**.

**Fecha de inicio:** Octubre 2025  
**Estado actual:** En desarrollo (ETAPA 0 - Configuración)

---

## 📝 Licencia

Este proyecto es de uso académico y educativo.
