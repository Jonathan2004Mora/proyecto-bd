"""
Modelos Pydantic para validación de datos
"""

from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime


# ========================================
# MODELOS DE RESPUESTA GENÉRICOS
# ========================================

class ResponseModel(BaseModel):
    """Respuesta estándar de la API"""
    success: bool
    message: str
    data: Optional[dict] = None


class ErrorResponse(BaseModel):
    """Respuesta de error estándar"""
    success: bool = False
    error: str
    detail: Optional[str] = None


# ========================================
# TABLESPACES
# ========================================

class TablespaceUsage(BaseModel):
    """Información de uso de tablespace"""
    tablespace_name: str
    total_mb: float
    used_mb: float
    free_mb: float
    percent_used: float


class CreateTablespaceRequest(BaseModel):
    """Request para crear tablespace"""
    tablespace_name: str = Field(..., min_length=1, max_length=30)
    datafile_path: str
    size_mb: int = Field(default=100, ge=1, le=32767)
    autoextend: bool = True
    max_size_mb: Optional[int] = Field(default=None, ge=1)


class ExtendTablespaceRequest(BaseModel):
    """Request para extender tablespace"""
    tablespace_name: str
    datafile_name: str
    size_mb: int = Field(..., ge=1)


# ========================================
# TUNING
# ========================================

class ExplainPlanRequest(BaseModel):
    """Request para obtener plan de ejecución"""
    sql_query: str = Field(..., min_length=1)
    statement_id: Optional[str] = None


class IndexOperationRequest(BaseModel):
    """Request para operaciones con índices"""
    operation: str = Field(..., pattern="^(CREATE|REBUILD|DROP|ANALYZE)$")
    schema_name: str
    table_name: str
    index_name: str
    columns: Optional[List[str]] = None


# ========================================
# PERFORMANCE
# ========================================

class SessionInfo(BaseModel):
    """Información de sesión activa"""
    sid: int
    serial: int
    username: Optional[str]
    status: str
    program: Optional[str]
    machine: Optional[str]
    sql_text: Optional[str]


class LockInfo(BaseModel):
    """Información de locks"""
    session_id: int
    lock_type: str
    mode_held: str
    object_name: Optional[str]


# ========================================
# AUDITORÍA
# ========================================

class EnableAuditRequest(BaseModel):
    """Request para habilitar auditoría"""
    enable: bool = True


class AuditRuleRequest(BaseModel):
    """Request para configurar regla de auditoría"""
    action: str = Field(..., pattern="^(CONNECT|SESSION|SELECT|INSERT|UPDATE|DELETE|ALL)$")
    object_schema: Optional[str] = None
    object_name: Optional[str] = None
    by_user: Optional[str] = None


class AuditEvent(BaseModel):
    """Evento de auditoría"""
    timestamp: datetime
    username: str
    action_name: str
    object_schema: Optional[str]
    object_name: Optional[str]
    returncode: int


# ========================================
# SEGURIDAD
# ========================================

class CreateUserRequest(BaseModel):
    """Request para crear usuario"""
    username: str = Field(..., min_length=1, max_length=30)
    password: str = Field(..., min_length=8)
    default_tablespace: str = "USERS"
    temporary_tablespace: str = "TEMP"
    quota_mb: Optional[int] = None


class CreateRoleRequest(BaseModel):
    """Request para crear rol"""
    role_name: str = Field(..., min_length=1, max_length=30)


class GrantRequest(BaseModel):
    """Request para otorgar permisos"""
    privilege: str
    object_schema: Optional[str] = None
    object_name: Optional[str] = None
    grantee: str


class GrantRoleRequest(BaseModel):
    """Request para asignar rol"""
    role_name: str
    grantee: str


# ========================================
# RESPALDOS
# ========================================

class CreateDirectoryRequest(BaseModel):
    """Request para crear directorio Oracle"""
    directory_name: str = Field(..., min_length=1, max_length=30)
    directory_path: str


class ExportRequest(BaseModel):
    """Request para exportar datos"""
    export_type: str = Field(..., pattern="^(TABLE|SCHEMA|FULL)$")
    directory_name: str = "RESPALDO"
    dump_file: str
    log_file: Optional[str] = None
    schemas: Optional[List[str]] = None
    tables: Optional[List[str]] = None


class ImportRequest(BaseModel):
    """Request para importar datos"""
    directory_name: str = "RESPALDO"
    dump_file: str
    log_file: Optional[str] = None
    schemas: Optional[List[str]] = None
    tables: Optional[List[str]] = None
    remap_schema: Optional[dict] = None


# ========================================
# LOGS
# ========================================

class LogEntry(BaseModel):
    """Entrada de log del sistema"""
    log_id: int
    timestamp: datetime
    module: str
    operation: str
    username: str
    status: str
    message: Optional[str]
