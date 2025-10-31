"""
Router de Tuning
Optimización de consultas e índices
"""

from fastapi import APIRouter, HTTPException
from app.models import ResponseModel, ExplainPlanRequest, IndexOperationRequest
from app.database import execute_query, execute_procedure

router = APIRouter()


@router.post("/explain", response_model=ResponseModel)
async def explain_plan(request: ExplainPlanRequest):
    """
    Obtiene el plan de ejecución de una consulta
    """
    try:
        # Llamar al procedimiento tun_explain_prc
        result = execute_procedure(
            "tun_explain_prc",
            {
                "p_sql_query": request.sql_query,
                "p_statement_id": request.statement_id or "EXPLAIN_PLAN_1"
            }
        )
        
        # Obtener el plan desde la vista
        plan = execute_query("SELECT * FROM tun_plan_vw ORDER BY id")
        
        return ResponseModel(
            success=True,
            message="Plan de ejecución generado",
            data={"plan": plan}
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/slow-queries")
async def get_slow_queries(limit: int = 10):
    """
    Lista las consultas más lentas
    """
    try:
        sql = f"SELECT * FROM tun_sql_slow_vw WHERE ROWNUM <= {limit}"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/index", response_model=ResponseModel)
async def manage_index(request: IndexOperationRequest):
    """
    Crea, reconstruye o elimina índices
    """
    try:
        result = execute_procedure(
            "tun_index_ops_prc",
            {
                "p_operation": request.operation,
                "p_schema": request.schema_name,
                "p_table": request.table_name,
                "p_index": request.index_name,
                "p_columns": ",".join(request.columns) if request.columns else None
            }
        )
        return ResponseModel(
            success=True,
            message=f"Operación {request.operation} en índice {request.index_name} completada",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/gather-stats", response_model=ResponseModel)
async def gather_statistics(schema: str, table: str = None):
    """
    Actualiza estadísticas de tablas
    """
    try:
        result = execute_procedure(
            "tun_gather_stats_prc",
            {
                "p_schema": schema,
                "p_table": table
            }
        )
        return ResponseModel(
            success=True,
            message="Estadísticas actualizadas",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
