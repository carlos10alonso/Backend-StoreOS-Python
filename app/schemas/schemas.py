from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import date, time
from typing import Literal

# ── Auth ──
class LoginRequest(BaseModel):
    nombre: str
    contrasena: str

class TokenResponse(BaseModel):
    access_token: str
    token_type: str
    usuario: dict

# ── Catálogos Simples ──
class AlmacenCreate(BaseModel):
    nombre: str = Field(min_length=1)

class LocalCreate(BaseModel):
    nombre: str = Field(min_length=1)

class CategoriaCreate(BaseModel):
    nombre: str = Field(min_length=1)

class ZonaCreate(BaseModel):
    id_almacen: int
    nombre: str = Field(min_length=1)

class EstanteCreate(BaseModel):
    id_local: int
    nombre: str = Field(min_length=1)

# ── Productos ──
class ProductoCreate(BaseModel):
    nombre: str
    precio_venta: float = Field(gt=0)
    precio_costo: float = Field(gt=0)
    cantidad: int = Field(ge=0)
    cantidad_minima: int = Field(ge=0)
    id_categoria: int
    id_estante: Optional[int] = None
    id_local: Optional[int] = None
    id_zona: Optional[int] = None
    id_almacen: Optional[int] = None

class ProductoUpdate(BaseModel):
    nombre: str
    precio_venta: float = Field(gt=0)
    precio_costo: float = Field(gt=0)
    cantidad_minima: int = Field(ge=0)
    id_categoria: int

class ProductoAddStock(BaseModel):
    cantidad_agregar: int = Field(gt=0)

# ── Ventas ──
class VentaDetalleItem(BaseModel):
    id_producto: int
    cantidad: int = Field(gt=0)

class VentaCreate(BaseModel):
    id_usuario: int
    fecha: date
    hora: time
    total: float = Field(gt=0)
    detalle: List[VentaDetalleItem]

# ── Movimientos / Traslados ──
class MovimientoCreate(BaseModel):
    id_producto: int
    cantidad: int = Field(gt=0)
    tipo: str
    motivo: Optional[str] = None
    # Para traslados (Almacen -> Local)
    id_estante_destino: Optional[int] = None
    id_local_destino: Optional[int] = None
    # Para devoluciones (Local -> Almacen)
    id_zona_destino: Optional[int] = None
    id_almacen_destino: Optional[int] = None

# -- Cierre --
class DetalleCierreItem(BaseModel):
    id_producto: int
    inicio: int
    entrada: int
    traslado: int
    ventas: int
    bajas: int
    total_disp: int
    importe: float
    final: int

class CierreCreate(BaseModel):
    id_usuario: int
    id_estante: int
    id_local: int
    fecha: date
    hora: time
    tipo: str
    total_final: float
    detalle: List[DetalleCierreItem]

# -- Esquemas Edicion (PUT) de Catalogos--
class AlmacenUpdate(BaseModel):
    nombre: str = Field(min_length=1)

class LocalUpdate(BaseModel):
    nombre: str = Field(min_length=1)

class CategoriaUpdate(BaseModel):
    nombre: str = Field(min_length=1)

class ZonaUpdate(BaseModel):
    id_almacen: int
    nombre: str = Field(min_length=1)

class EstanteUpdate(BaseModel):
    id_local: int
    nombre: str = Field(min_length=1)

# -- Usuarios --
class UsuarioCreate(BaseModel):
    nombre: str
    contrasena: str
    rol: Literal['admin', 'vendedor', 'almacenero']
    id_local: Optional[int] = None
    id_almacen: Optional[int] = None

class UsuarioUpdate(BaseModel):
    nombre: str
    contrasena: Optional[str] = None
    rol: Literal['admin', 'vendedor', 'almacenero']
    id_local: Optional[int] = None
    id_almacen: Optional[int] = None

# -- Trabajadores --
class TrabajadorCreate(BaseModel):
    nombre: str
    carnet_identidad: str
    cargo: str
    tipo_pago: Literal['fijo', 'fijo_comision', 'comision']
    salario_base: float
    porcentaje_comision: float = Field(ge=0, le=100)
    id_usuario: Optional[int] = None
    id_local: int

class TrabajadorUpdate(TrabajadorCreate):
    id_trabajador: int

# -- Pagos --
class PagoCreate(BaseModel):
    id_trabajador: int
    fecha: date
    salario_base: float = 0
    comision: float = 0
    monto: float = Field(gt=0)
    periodo: str = Field(pattern=r"^\d{4}-\d{2}$", description="Formato YYYY-MM")

# -- Alertas --
class AlertaUpdate(BaseModel):
    id_alerta: int