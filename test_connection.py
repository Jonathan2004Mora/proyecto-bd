# Prueba de Conexión a Oracle
# Ejecutar: python test_connection.py

from app.database import test_connection
from app.config import settings

print("=" * 60)
print("🔌 PRUEBA DE CONEXIÓN A ORACLE DATABASE")
print("=" * 60)
print()
print(f"📋 Configuración:")
print(f"   Usuario: {settings.db_user}")
print(f"   DSN: {settings.db_dsn}")
print()
print("🔄 Intentando conectar...")
print()

try:
    result = test_connection()
    
    if result["success"]:
        print("✅ ¡CONEXIÓN EXITOSA!")
        print(f"   Mensaje: {result['message']}")
        print(f"   Datos: {result['data']}")
    else:
        print("❌ ERROR EN LA CONEXIÓN")
        print(f"   Mensaje: {result['message']}")
        print(f"   Error: {result.get('error', 'Desconocido')}")
except Exception as e:
    print("❌ EXCEPCIÓN AL CONECTAR")
    print(f"   Error: {str(e)}")

print()
print("=" * 60)
