# StoreOS - Backend en Python (FastAPI)

Este es el backend del sistema de inventario y ventas (StoreOS), migrado exitosamente desde PHP a Python utilizando **FastAPI** y **PostgreSQL** como base de datos.

## Tecnologias utilizadas
- Python 3.10+
- FastAPI
- SQLAlchemy (ORM)
- PostgreSQL
- PyJWT (Autenticacion con tokens JWT)
- Swagger UI (Documentacion interactiva)

---

## Guia de instalacion y Ejecucion

Sigue estos pasos para clonar y ejecutar el proyecto en tu maquina local.

### 1. Clonar el repositorio
Abre tu terminal y ejecuta:
```bash
git clone https://github.com/carlos10alonso/Backend-StoreOS-Python.git
cd TU_REPOSITORIO


Paso 2. Crear y activar el entorno virtual
- En Windows (CMD)

python -m venv venv
venv\Scripts\activate

- En Mac/Linux


python3 -m venv venv
source venv\bin\activate

Paso 3. Instalar las dependencias

Con el entorno virtual activado, ejecuta:

pip install -r requirements.txt

(NOTA: Si tienes problemas de red, usa 
pip install -r requirements.txt --default-timeout=1000).


Paso 4. Configurar la Base de Datos

1. Asegurate de tener PostgreSQL instalado y corriendo

2. Abre pgAdmin y crea una base de datos vacia.

3. Restaura la estructura y los datos usando el archivo sistema_supermercado_python.sql incluido en este repositorio
   * En pgAdmin: Clic Derecho en la base de datos -> Restore...-> Seleccionar el archivo .sql.


Paso 5. Configurar las variables de entorno

Abre el archivo .env y coloca tus credenciales de PostgreSQL:
DATABASE_URL=postgresql+psycopg2://postgres:TU_CONTRASENA_AQUI@localhost:5432/NOMBRE_BD

(Reemplaza TU_CONTRASENA_AQUI por la contraseña que usaste al instalar PostgreSQL, y cambia NOMBRE_BD por la base de datos que creaste).


Paso 6. Ejecutar el servidor

Una vez configurado todo, levanta el servidor con Uvicornm (cmd)

uvicorn app.main:app --reload