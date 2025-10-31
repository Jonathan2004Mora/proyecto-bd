"""
Router de Logs
Consulta de registros del sistema
"""

from fastapi import APIRouter, HTTPException
from datetime import datetime, timedelta
from app.database import execute_query

router = APIRouter()


@router.get("/")
async def get_logs(
    module: str = None,
    limit: int = 100,
    days: int = 7
):
    """
    Lista logs del sistema
    
    Args:
        module: Filtrar por módulo específico
        limit: Límite de registros
        days: Días hacia atrás
    """
    try:
        base_sql = """
            SELECT 
                log_id,
                timestamp,
                module,
                operation,
                username,
                status,
                message
            FROM app_audit_ops
            WHERE timestamp >= SYSDATE - :days
        """
        
        params = {"days": days}
        
        if module:
            base_sql += " AND module = :module"
            params["module"] = module
        
        base_sql += f" ORDER BY timestamp DESC FETCH FIRST {limit} ROWS ONLY"
        
        results = execute_query(base_sql, params)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/modules")
async def get_available_modules():
    """
    Lista módulos disponibles en los logs
    """
    try:
        sql = "SELECT DISTINCT module FROM app_audit_ops ORDER BY module"
        results = execute_query(sql)
        return [r["module"] for r in results]
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/stats")
async def get_log_statistics():
    """
    Estadísticas de operaciones por módulo
    """
    try:
        sql = """
            SELECT 
                module,
                COUNT(*) as total_operations,
                SUM(CASE WHEN status = 'SUCCESS' THEN 1 ELSE 0 END) as successful,
                SUM(CASE WHEN status = 'ERROR' THEN 1 ELSE 0 END) as errors
            FROM app_audit_ops
            WHERE timestamp >= SYSDATE - 7
            GROUP BY module
            ORDER BY total_operations DESC
        """
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
