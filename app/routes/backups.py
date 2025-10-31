"""
Router de Respaldos
Exportación, importación y gestión de backups
"""

from fastapi import APIRouter, HTTPException
from app.models import (
    ResponseModel,
    CreateDirectoryRequest,
    ExportRequest,
    ImportRequest
)
from app.database import execute_query, execute_procedure

router = APIRouter()


@router.get("/directories")
async def list_directories():
    """
    Lista directorios de Oracle
    """
    try:
        results = execute_query("SELECT * FROM bkp_directories_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/directory", response_model=ResponseModel)
async def create_directory(request: CreateDirectoryRequest):
    """
    Crea un directorio Oracle para backups
    """
    try:
        result = execute_procedure(
            "bkp_directory_prc",
            {
                "p_directory_name": request.directory_name,
                "p_directory_path": request.directory_path
            }
        )
        return ResponseModel(
            success=True,
            message=f"Directorio {request.directory_name} creado",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/export", response_model=ResponseModel)
async def export_data(request: ExportRequest):
    """
    Exporta datos usando Data Pump (EXPDP)
    """
    try:
        result = execute_procedure(
            "bkp_export_prc",
            {
                "p_export_type": request.export_type,
                "p_directory": request.directory_name,
                "p_dump_file": request.dump_file,
                "p_log_file": request.log_file or f"{request.dump_file}.log",
                "p_schemas": ",".join(request.schemas) if request.schemas else None,
                "p_tables": ",".join(request.tables) if request.tables else None
            }
        )
        return ResponseModel(
            success=True,
            message=f"Exportación iniciada: {request.dump_file}",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/import", response_model=ResponseModel)
async def import_data(request: ImportRequest):
    """
    Importa datos usando Data Pump (IMPDP)
    """
    try:
        result = execute_procedure(
            "bkp_import_prc",
            {
                "p_directory": request.directory_name,
                "p_dump_file": request.dump_file,
                "p_log_file": request.log_file or f"{request.dump_file}_import.log",
                "p_schemas": ",".join(request.schemas) if request.schemas else None,
                "p_tables": ",".join(request.tables) if request.tables else None
            }
        )
        return ResponseModel(
            success=True,
            message=f"Importación iniciada desde: {request.dump_file}",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/files")
async def list_backup_files():
    """
    Lista archivos de backup disponibles
    """
    try:
        results = execute_query("SELECT * FROM bkp_files_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/purge", response_model=ResponseModel)
async def purge_old_backups(days: int = 7):
    """
    Elimina backups antiguos
    """
    try:
        result = execute_procedure(
            "bkp_purge_prc",
            {
                "p_days_old": days
            }
        )
        return ResponseModel(
            success=True,
            message=f"Backups anteriores a {days} días eliminados",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
