"""
Configuración global de la aplicación
Usa Pydantic Settings para validación automática
"""

from pydantic_settings import BaseSettings
from typing import Optional
import os


class Settings(BaseSettings):
    """
    Configuración de la aplicación con validación Pydantic
    """
    
    # Base de datos Oracle
    db_user: str
    db_pass: str
    db_dsn: str
    
    # Aplicación
    app_host: str = "0.0.0.0"
    app_port: int = 8000
    app_reload: bool = True
    debug: bool = True
    
    # Seguridad
    secret_key: str = "dev-secret-key-CHANGE-IN-PRODUCTION"
    algorithm: str = "HS256"
    
    # Logs
    log_level: str = "INFO"
    
    class Config:
        env_file = ".env"
        case_sensitive = False


# Instancia global de configuración
settings = Settings()


def get_oracle_connection_string() -> str:
    """
    Genera la cadena de conexión para Oracle
    """
    return f"{settings.db_user}/{settings.db_pass}@{settings.db_dsn}"


def get_connection_params() -> dict:
    """
    Retorna parámetros de conexión como diccionario
    """
    return {
        "user": settings.db_user,
        "password": settings.db_pass,
        "dsn": settings.db_dsn
    }
