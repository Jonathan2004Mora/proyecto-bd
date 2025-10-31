"""
Router de Tablespaces
Gestión de tablespaces y datafiles
"""

from fastapi import APIRouter, HTTPException
from typing import List
from app.models import (
    ResponseModel, 
    TablespaceUsage, 
    CreateTablespaceRequest,
    ExtendTablespaceRequest
)
from app.database import execute_query, execute_procedure, execute_statement

router = APIRouter()


@router.get("/list", response_model=List[TablespaceUsage])
async def list_tablespaces():
    """
    Lista todos los tablespaces con información de uso
    """
    try:
        # Nota: Esta vista será creada en la ETAPA 1
        sql = "SELECT * FROM ts_tablespace_usage_vw"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/create", response_model=ResponseModel)
async def create_tablespace(request: CreateTablespaceRequest):
    """
    Crea un nuevo tablespace
    """
    try:
        # Llamar al procedimiento ts_create_prc (será creado en ETAPA 1)
        result = execute_procedure(
            "ts_create_prc",
            {
                "p_tablespace_name": request.tablespace_name,
                "p_datafile_path": request.datafile_path,
                "p_size_mb": request.size_mb,
                "p_autoextend": 1 if request.autoextend else 0,
                "p_max_size_mb": request.max_size_mb or 0
            }
        )
        return ResponseModel(
            success=True,
            message=f"Tablespace {request.tablespace_name} creado exitosamente",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.put("/extend", response_model=ResponseModel)
async def extend_tablespace(request: ExtendTablespaceRequest):
    """
    Extiende un datafile de tablespace
    """
    try:
        result = execute_procedure(
            "ts_extend_file_prc",
            {
                "p_tablespace_name": request.tablespace_name,
                "p_datafile_name": request.datafile_name,
                "p_size_mb": request.size_mb
            }
        )
        return ResponseModel(
            success=True,
            message=f"Tablespace {request.tablespace_name} extendido",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/{tablespace_name}", response_model=ResponseModel)
async def drop_tablespace(tablespace_name: str, including_contents: bool = True):
    """
    Elimina un tablespace
    """
    try:
        result = execute_procedure(
            "ts_drop_prc",
            {
                "p_tablespace_name": tablespace_name,
                "p_including_contents": 1 if including_contents else 0
            }
        )
        return ResponseModel(
            success=True,
            message=f"Tablespace {tablespace_name} eliminado",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/datafiles")
async def list_datafiles():
    """
    Lista todos los datafiles
    """
    try:
        sql = "SELECT * FROM ts_datafiles_vw"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
