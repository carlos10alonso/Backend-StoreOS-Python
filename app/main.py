from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.openapi.docs import get_swagger_ui_html
from app import models, database
from app.routes import auth, productos, ventas, inventario, cierres, catalogos, usuarios, trabajadores, pagos, alertas

app = FastAPI(
    title="StoreOS API",
    description="Backend en Python (FastAPI) para el sistema de inventario",
    version="1.0.0",
    docs_url=None,   # Apagamos el docs por defecto (el que busca en internet)
    redoc_url=None
)

# Montamos la carpeta static para que FastAPI pueda leer los archivos locales
app.mount("/static", StaticFiles(directory="static"), name="static")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
def on_startup():
    try:
        with database.engine.connect() as conn:
            print(" Conexión a PostgreSQL OK")
    except Exception as e:
        print(f" Error de conexión a PostgreSQL: {e}")

# ─── Routers ───
from app.routes import auth, productos, ventas, inventario, cierres, catalogos, usuarios, trabajadores, pagos, alertas

app.include_router(auth.router, tags=["Autenticación"])
app.include_router(productos.router, tags=["Productos"])
app.include_router(ventas.router, tags=["Ventas"])
app.include_router(inventario.router, tags=["Inventario y Traslados"])
app.include_router(cierres.router, tags=["Cierres de Turno"])
app.include_router(catalogos.router, tags=["Catalogos Basicos"])
app.include_router(usuarios.router, tags=["Usuarios"])
app.include_router(trabajadores.router, tags=["Trabajadores"])
app.include_router(pagos.router, tags=["Pagos"])
app.include_router(alertas.router, tags=["Alertas"])

@app.get("/", tags=["Sistema"], include_in_schema=False)
def inicio():
    return {"mensaje": "Bienvenido a la API de StoreOS"}

@app.get("/health", tags=["Sistema"], include_in_schema=False)
def health():
    return {"status": "ok", "mensaje": "API funcionando"}

# ─── Interfaz Swagger UI Local ───
@app.get("/docs", include_in_schema=False)
async def custom_swagger_ui_html():
    return get_swagger_ui_html(
        openapi_url=app.openapi_url,
        title=app.title + " - Swagger UI",
        swagger_js_url="/static/swagger-ui-bundle.js",  # Archivo local
        swagger_css_url="/static/swagger-ui.css",       # Archivo local
        swagger_ui_parameters={"sintaxHighlight": False}
    )

from fastapi.openapi.utils import get_openapi

def custom_openapi():
    if app.openapi_schema:
        return app.openapi_schema
    openapi_schema = get_openapi(
        title=app.title,
        version=app.version,
        description=app.description,
        routes=app.routes,
    )

    openapi_schema["openapi"] = "3.0.2"
    app.openapi_schema = openapi_schema
    return app.openapi_schema

app.openapi = custom_openapi
