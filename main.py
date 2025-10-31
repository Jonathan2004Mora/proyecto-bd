"""
Aplicación principal FastAPI
Sistema de Administración Oracle 21c XE
"""

from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from fastapi.responses import HTMLResponse
from fastapi.middleware.cors import CORSMiddleware
import uvicorn

from app.config import settings
from app.routes import tablespaces, tuning, performance, audit, security, backups, logs

# ========================================
# CONFIGURACIÓN DE LA APLICACIÓN
# ========================================

app = FastAPI(
    title="Sistema de Administración Oracle 21c XE",
    description="Gestión de tablespaces, tuning, performance, auditoría, seguridad y respaldos",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Configurar CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Montar archivos estáticos
app.mount("/static", StaticFiles(directory="app/static"), name="static")

# Configurar templates
templates = Jinja2Templates(directory="app/templates")

# ========================================
# REGISTRO DE ROUTERS
# ========================================

app.include_router(tablespaces.router, prefix="/tablespaces", tags=["Tablespaces"])
app.include_router(tuning.router, prefix="/tuning", tags=["Tuning"])
app.include_router(performance.router, prefix="/performance", tags=["Performance"])
app.include_router(audit.router, prefix="/audit", tags=["Auditoría"])
app.include_router(security.router, prefix="/security", tags=["Seguridad"])
app.include_router(backups.router, prefix="/backups", tags=["Respaldos"])
app.include_router(logs.router, prefix="/logs", tags=["Logs"])

# ========================================
# RUTAS PRINCIPALES
# ========================================

@app.get("/", response_class=HTMLResponse)
async def home():
    """
    Página principal / dashboard
    """
    return """
    <!DOCTYPE html>
    <html lang="es">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Sistema de Administración Oracle 21c XE</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    </head>
    <body>
        <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
            <div class="container-fluid">
                <a class="navbar-brand" href="/">🗄️ Oracle Admin</a>
                <div class="navbar-nav">
                    <a class="nav-link" href="/docs">📚 API Docs</a>
                </div>
            </div>
        </nav>
        <div class="container mt-5">
            <h1 class="text-center mb-4">🗄️ Sistema de Administración Oracle 21c XE</h1>
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">🧱 Tablespaces</h5>
                            <p class="card-text">Administración de tablespaces y datafiles</p>
                            <a href="/docs#/Tablespaces" class="btn btn-primary">Gestionar</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">🚀 Tuning</h5>
                            <p class="card-text">Optimización de consultas e índices</p>
                            <a href="/docs#/Tuning" class="btn btn-primary">Optimizar</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">📈 Performance</h5>
                            <p class="card-text">Monitoreo de rendimiento en tiempo real</p>
                            <a href="/docs#/Performance" class="btn btn-primary">Monitorear</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">📝 Auditoría</h5>
                            <p class="card-text">Control de eventos y auditoría</p>
                            <a href="/docs#/Auditoría" class="btn btn-primary">Auditar</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">👤 Seguridad</h5>
                            <p class="card-text">Gestión de usuarios, roles y permisos</p>
                            <a href="/docs#/Seguridad" class="btn btn-primary">Administrar</a>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">💾 Respaldos</h5>
                            <p class="card-text">Exportación, importación y recuperación</p>
                            <a href="/docs#/Respaldos" class="btn btn-primary">Respaldar</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    </body>
    </html>
    """


@app.get("/health")
async def health_check():
    """
    Endpoint de salud de la aplicación
    """
    return {
        "status": "ok",
        "app": "Oracle Admin System",
        "version": "1.0.0"
    }


# ========================================
# PUNTO DE ENTRADA
# ========================================

if __name__ == "__main__":
    uvicorn.run(
        "app:app",
        host=settings.app_host,
        port=settings.app_port,
        reload=settings.app_reload
    )
