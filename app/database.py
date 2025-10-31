"""
Utilidades para conexión y ejecución en Oracle
"""

try:
    import cx_Oracle
    ORACLE_AVAILABLE = True
except ImportError:
    ORACLE_AVAILABLE = False
    print("ADVERTENCIA: cx_Oracle no disponible. Funciones de BD no funcionaran.")
    print("Para usar Oracle, instala Oracle Instant Client y cx_Oracle.")
    # Crear clase mock para desarrollo
    class cx_Oracle:
        class Error(Exception):
            pass
        @staticmethod
        def connect(*args, **kwargs):
            raise ConnectionError("Oracle no disponible - instalar cx_Oracle y Oracle Client")

from contextlib import contextmanager
from typing import List, Dict, Any, Optional
from app.config import get_connection_params


@contextmanager
def get_db_connection():
    """
    Context manager para conexión a Oracle
    Asegura cierre automático de la conexión
    """
    conn = None
    try:
        params = get_connection_params()
        conn = cx_Oracle.connect(**params)
        yield conn
    except cx_Oracle.Error as e:
        if conn:
            conn.rollback()
        raise Exception(f"Error de base de datos: {str(e)}")
    finally:
        if conn:
            conn.close()


def execute_query(sql: str, params: dict = None) -> List[Dict[str, Any]]:
    """
    Ejecuta una consulta SELECT y retorna resultados como lista de diccionarios
    
    Args:
        sql: Query SQL a ejecutar
        params: Parámetros nombrados (opcional)
    
    Returns:
        Lista de diccionarios con los resultados
    """
    with get_db_connection() as conn:
        cursor = conn.cursor()
        try:
            if params:
                cursor.execute(sql, params)
            else:
                cursor.execute(sql)
            
            # Obtener nombres de columnas
            columns = [col[0].lower() for col in cursor.description]
            
            # Convertir filas a diccionarios
            results = []
            for row in cursor:
                results.append(dict(zip(columns, row)))
            
            return results
        finally:
            cursor.close()


def execute_procedure(proc_name: str, params: dict = None) -> dict:
    """
    Ejecuta un procedimiento almacenado
    
    Args:
        proc_name: Nombre del procedimiento
        params: Parámetros del procedimiento
    
    Returns:
        Diccionario con el resultado
    """
    with get_db_connection() as conn:
        cursor = conn.cursor()
        try:
            if params:
                cursor.callproc(proc_name, list(params.values()))
            else:
                cursor.callproc(proc_name)
            
            conn.commit()
            return {"success": True, "message": f"Procedimiento {proc_name} ejecutado correctamente"}
        except cx_Oracle.Error as e:
            conn.rollback()
            error_obj, = e.args
            raise Exception(f"Error ejecutando procedimiento: {error_obj.message}")
        finally:
            cursor.close()


def execute_statement(sql: str, params: dict = None, commit: bool = True) -> dict:
    """
    Ejecuta un statement SQL (INSERT, UPDATE, DELETE, DDL)
    
    Args:
        sql: Statement SQL
        params: Parámetros (opcional)
        commit: Si debe hacer commit (default: True)
    
    Returns:
        Diccionario con el resultado
    """
    with get_db_connection() as conn:
        cursor = conn.cursor()
        try:
            if params:
                cursor.execute(sql, params)
            else:
                cursor.execute(sql)
            
            if commit:
                conn.commit()
            
            rowcount = cursor.rowcount
            return {
                "success": True,
                "message": f"Statement ejecutado correctamente",
                "rows_affected": rowcount
            }
        except cx_Oracle.Error as e:
            conn.rollback()
            error_obj, = e.args
            raise Exception(f"Error ejecutando statement: {error_obj.message}")
        finally:
            cursor.close()


def test_connection() -> dict:
    """
    Prueba la conexión a la base de datos
    
    Returns:
        Diccionario con el resultado de la prueba
    """
    try:
        result = execute_query("SELECT 1 AS test FROM dual")
        return {
            "success": True,
            "message": "Conexión exitosa a Oracle",
            "data": result
        }
    except Exception as e:
        return {
            "success": False,
            "message": "Error en la conexión",
            "error": str(e)
        }
