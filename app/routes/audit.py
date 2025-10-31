"""
Router de Auditoría
Control y consulta de eventos de auditoría
"""

from fastapi import APIRouter, HTTPException
from app.models import ResponseModel, EnableAuditRequest, AuditRuleRequest
from app.database import execute_query, execute_procedure

router = APIRouter()


@router.get("/status")
async def get_audit_status():
    """
    Obtiene el estado de la auditoría
    """
    try:
        results = execute_query("SELECT * FROM aud_status_vw")
        return results[0] if results else {}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/enable", response_model=ResponseModel)
async def enable_audit(request: EnableAuditRequest):
    """
    Habilita o deshabilita la auditoría
    Requiere reinicio de la base de datos
    """
    try:
        result = execute_procedure(
            "aud_enable_prc",
            {
                "p_enable": 1 if request.enable else 0
            }
        )
        return ResponseModel(
            success=True,
            message="Auditoría configurada. Se requiere reinicio de la BD para aplicar cambios",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/rule", response_model=ResponseModel)
async def configure_audit_rule(request: AuditRuleRequest):
    """
    Configura una regla de auditoría
    """
    try:
        result = execute_procedure(
            "aud_rule_prc",
            {
                "p_action": request.action,
                "p_object_schema": request.object_schema,
                "p_object_name": request.object_name,
                "p_by_user": request.by_user
            }
        )
        return ResponseModel(
            success=True,
            message=f"Regla de auditoría para {request.action} configurada",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/events")
async def get_audit_events(limit: int = 100):
    """
    Lista eventos de auditoría registrados
    """
    try:
        sql = f"SELECT * FROM aud_events_vw WHERE ROWNUM <= {limit} ORDER BY timestamp DESC"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
