"""
Router de Seguridad
Gestión de usuarios, roles y permisos
"""

from fastapi import APIRouter, HTTPException
from app.models import (
    ResponseModel,
    CreateUserRequest,
    CreateRoleRequest,
    GrantRequest,
    GrantRoleRequest
)
from app.database import execute_query, execute_procedure

router = APIRouter()


@router.get("/users")
async def list_users():
    """
    Lista todos los usuarios
    """
    try:
        results = execute_query("SELECT * FROM sec_users_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/roles")
async def list_roles():
    """
    Lista todos los roles
    """
    try:
        results = execute_query("SELECT * FROM sec_roles_vw")
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.get("/grants")
async def list_grants(username: str = None):
    """
    Lista permisos otorgados
    """
    try:
        if username:
            sql = f"SELECT * FROM sec_grants_made_vw WHERE grantee = '{username}'"
        else:
            sql = "SELECT * FROM sec_grants_made_vw"
        results = execute_query(sql)
        return results
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/user", response_model=ResponseModel)
async def create_user(request: CreateUserRequest):
    """
    Crea un nuevo usuario
    """
    try:
        result = execute_procedure(
            "sec_user_prc",
            {
                "p_operation": "CREATE",
                "p_username": request.username,
                "p_password": request.password,
                "p_default_tablespace": request.default_tablespace,
                "p_temp_tablespace": request.temporary_tablespace,
                "p_quota_mb": request.quota_mb or 0
            }
        )
        return ResponseModel(
            success=True,
            message=f"Usuario {request.username} creado exitosamente",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.delete("/user/{username}", response_model=ResponseModel)
async def drop_user(username: str, cascade: bool = False):
    """
    Elimina un usuario
    """
    try:
        result = execute_procedure(
            "sec_user_prc",
            {
                "p_operation": "DROP",
                "p_username": username,
                "p_cascade": 1 if cascade else 0
            }
        )
        return ResponseModel(
            success=True,
            message=f"Usuario {username} eliminado",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/role", response_model=ResponseModel)
async def create_role(request: CreateRoleRequest):
    """
    Crea un nuevo rol
    """
    try:
        result = execute_procedure(
            "sec_role_prc",
            {
                "p_operation": "CREATE",
                "p_role_name": request.role_name
            }
        )
        return ResponseModel(
            success=True,
            message=f"Rol {request.role_name} creado",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/grant", response_model=ResponseModel)
async def grant_privilege(request: GrantRequest):
    """
    Otorga un permiso a un usuario o rol
    """
    try:
        result = execute_procedure(
            "sec_grant_prc",
            {
                "p_privilege": request.privilege,
                "p_object_schema": request.object_schema,
                "p_object_name": request.object_name,
                "p_grantee": request.grantee
            }
        )
        return ResponseModel(
            success=True,
            message=f"Permiso {request.privilege} otorgado a {request.grantee}",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))


@router.post("/grant-role", response_model=ResponseModel)
async def grant_role(request: GrantRoleRequest):
    """
    Asigna un rol a un usuario
    """
    try:
        result = execute_procedure(
            "sec_grant_role_prc",
            {
                "p_role_name": request.role_name,
                "p_grantee": request.grantee
            }
        )
        return ResponseModel(
            success=True,
            message=f"Rol {request.role_name} asignado a {request.grantee}",
            data=result
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))
