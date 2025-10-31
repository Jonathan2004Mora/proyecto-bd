"""
Router de Performance
Monitoreo de rendimiento del sistema
"""

from fastapi import APIRouter, HTTPException
from app.models import ResponseModel
from app.database import execute_query, execute_procedure

router = APIRouter()


@router.get("/dashboard")
async def get_performance_dashboard():
    """
    Dashboard completo de métricas de performance
    """
    try:
        sessions = execute_query("SELECT * FROM perf_sessions_vw")
        locks = execute_query("SELECT * FROM perf_locks_vw")
        top_sql = execute_query("SELECT * FROM perf_sql_top_vw WHERE ROWNUM <= 10")
        sysstats = execute_query("SELECT * FROM perf_sysstats_vw")
        
        return {
            "sessions": sessions,
            "locks": locks,
            "top_sql": top_sql,
            "system_stats": sysstats
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/sessions")
async def get_active_sessions():
    """
    Lista sesiones activas
    """
    try:
        results = execute_query("SELECT * FROM perf_sessions_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/locks")
async def get_locks():
    """
    Lista locks activos
    """
    try:
        results = execute_query("SELECT * FROM perf_locks_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/top-sql")
async def get_top_sql(limit: int = 20):
    """
    Consultas SQL más costosas
    """
    try:
        sql = f"SELECT * FROM perf_sql_top_vw WHERE ROWNUM <= {limit}"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/sample", response_model=ResponseModel)
async def create_performance_sample():
    """
    Crea un snapshot de métricas de rendimiento
    """
    try:
        result = execute_procedure("perf_sample_prc")
        return ResponseModel(
            success=True,
            message="Snapshot de performance creado",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
