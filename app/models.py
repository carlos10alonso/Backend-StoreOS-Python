from sqlalchemy import (
    Column, Integer, String, Numeric, Boolean, Date, Time, DateTime,
    ForeignKey, ForeignKeyConstraint, CheckConstraint, Text, func
)
from app.database import Base

# ══════════════════════════════════════════════════════════
# Catálogos
# ══════════════════════════════════════════════════════════
class Almacen(Base):
    __tablename__ = "almacen"
    id_almacen = Column(Integer, primary_key=True)
    nombre = Column(String(100), nullable=False)

class Local(Base):
    __tablename__ = "local"
    id_local = Column(Integer, primary_key=True)
    nombre = Column(String(100), nullable=False)

class Categoria(Base):
    __tablename__ = "categoria"
    id_categoria = Column(Integer, primary_key=True)
    nombre = Column(String(100), nullable=False, unique=True)

class ZonaAlmacen(Base):
    __tablename__ = "zona_almacen"
    id_zona = Column(Integer, primary_key=True)
    id_almacen = Column(Integer, ForeignKey("almacen.id_almacen", ondelete="CASCADE"), primary_key=True)
    nombre = Column(String(100), nullable=False)

class Estante(Base):
    __tablename__ = "estante"
    id_estante = Column(Integer, primary_key=True)
    id_local = Column(Integer, ForeignKey("local.id_local", ondelete="CASCADE"), primary_key=True)
    nombre = Column(String(100), nullable=False)

# ══════════════════════════════════════════════════════════
# Usuarios y trabajadores
# ══════════════════════════════════════════════════════════
class Usuario(Base):
    __tablename__ = "usuario"
    id_usuario = Column(Integer, primary_key=True)
    nombre = Column(String(100), nullable=False, unique=True)
    contrasena = Column(String(255), nullable=False)
    rol = Column(String(20), nullable=False)
    id_local = Column(Integer, ForeignKey("local.id_local", ondelete="SET NULL"), nullable=True)
    id_almacen = Column(Integer, ForeignKey("almacen.id_almacen", ondelete="SET NULL"), nullable=True)

    __table_args__ = (
        CheckConstraint("rol IN ('admin','vendedor','almacenero')", name="usuario_rol_check"),
    )

class Trabajador(Base):
    __tablename__ = "trabajador"
    id_trabajador = Column(Integer, primary_key=True)
    nombre = Column(String(100), nullable=False)
    carnet_identidad = Column(String(20), nullable=False, unique=True)
    cargo = Column(String(50), nullable=False)
    tipo_pago = Column(String(20), nullable=False)
    salario_base = Column(Numeric(12, 2), nullable=False, server_default="0")
    porcentaje_comision = Column(Numeric(5, 2), nullable=False, server_default="0")
    id_usuario = Column(Integer, ForeignKey("usuario.id_usuario", ondelete="SET NULL"), nullable=True)
    id_local = Column(Integer, ForeignKey("local.id_local"), nullable=False)

    __table_args__ = (
        CheckConstraint(
            "tipo_pago IN ('fijo','fijo_comision','por_hora','comision')",
            name="trabajador_tipo_pago_check",
        ),
        CheckConstraint(
            "porcentaje_comision >= 0 AND porcentaje_comision <= 100",
            name="trabajador_porcentaje_comision_check",
        ),
    )

# ══════════════════════════════════════════════════════════
# Producto
# ══════════════════════════════════════════════════════════
class Producto(Base):
    __tablename__ = "producto"
    id_producto = Column(Integer, primary_key=True)
    nombre = Column(String(150), nullable=False)
    precio_venta = Column(Numeric(10, 2), nullable=False)
    precio_costo = Column(Numeric(10, 2), nullable=False)
    cantidad_minima = Column(Integer, nullable=False)
    id_categoria = Column(Integer, ForeignKey("categoria.id_categoria"), nullable=False)
    id_estante = Column(Integer, nullable=True)
    id_local = Column(Integer, nullable=True)
    id_zona = Column(Integer, nullable=True)
    id_almacen = Column(Integer, nullable=True)
    cantidad = Column(Integer, nullable=False, server_default="0")

    __table_args__ = (
        CheckConstraint("cantidad >= 0", name="producto_cantidad_check"),
        CheckConstraint("precio_venta > 0", name="producto_precio_venta_check"),
        CheckConstraint("precio_costo > 0", name="producto_precio_costo_check"),
        CheckConstraint("cantidad_minima >= 0", name="producto_stock_minimo_check"),
        ForeignKeyConstraint(
            ["id_estante", "id_local"],
            ["estante.id_estante", "estante.id_local"],
            name="fk_producto_estante",
        ),
        ForeignKeyConstraint(
            ["id_zona", "id_almacen"],
            ["zona_almacen.id_zona", "zona_almacen.id_almacen"],
            name="fk_producto_zona",
        ),
    )

# ══════════════════════════════════════════════════════════
# Ventas
# ══════════════════════════════════════════════════════════
class Venta(Base):
    __tablename__ = "venta"
    id_venta = Column(Integer, primary_key=True)
    fecha = Column(Date, nullable=False)
    hora = Column(Time, nullable=False)
    total = Column(Numeric(12, 2), nullable=False, server_default="0")
    comision = Column(Numeric(12, 2), nullable=False, server_default="0")
    id_cierre = Column(Integer, ForeignKey("cierre_turno.id_cierre", ondelete="CASCADE"), nullable=True)
    id_usuario = Column(Integer, ForeignKey("usuario.id_usuario"), nullable=False)

class DetalleVenta(Base):
    __tablename__ = "detalle_venta"
    id_detalle_venta = Column(Integer, primary_key=True)
    id_venta = Column(Integer, ForeignKey("venta.id_venta", ondelete="CASCADE"), primary_key=True)
    id_producto = Column(Integer, ForeignKey("producto.id_producto"), nullable=False)
    cantidad = Column(Integer, nullable=False)
    precio_unitario = Column(Numeric(10, 2), nullable=False)
    importe = Column(Numeric(12, 2), nullable=False)

    __table_args__ = (
        CheckConstraint("cantidad > 0", name="detalle_venta_cantidad_check"),
        CheckConstraint("precio_unitario > 0", name="detalle_venta_precio_unitario_check"),
    )

# ══════════════════════════════════════════════════════════
# Cierres
# ══════════════════════════════════════════════════════════
class CierreTurno(Base):
    __tablename__ = "cierre_turno"
    id_cierre = Column(Integer, primary_key=True)
    fecha = Column(Date, nullable=False)
    hora = Column(Time, nullable=False)
    tipo = Column(String(20), nullable=False)
    total_final = Column(Numeric(12, 2), nullable=False, server_default="0")
    id_usuario = Column(Integer, ForeignKey("usuario.id_usuario"), nullable=False)
    id_estante = Column(Integer, nullable=False)
    id_local = Column(Integer, nullable=False)

    __table_args__ = (
        CheckConstraint("tipo IN ('diario','mensual')", name="cierre_turno_tipo_check"),
        ForeignKeyConstraint(
            ["id_estante", "id_local"],
            ["estante.id_estante", "estante.id_local"],
            name="fk_cierre_estante",
        ),
    )

class DetalleCierre(Base):
    __tablename__ = "detalle_cierre"
    id_detalle = Column(Integer, primary_key=True)
    id_cierre = Column(Integer, ForeignKey("cierre_turno.id_cierre", ondelete="CASCADE"), primary_key=True)
    id_producto = Column(Integer, ForeignKey("producto.id_producto"), nullable=False)
    inicio = Column(Integer, nullable=False, server_default="0")
    entrada = Column(Integer, nullable=False, server_default="0")
    traslado = Column(Integer, nullable=False, server_default="0")
    ventas = Column(Integer, nullable=False, server_default="0")
    bajas = Column(Integer, nullable=False, server_default="0")
    total_disp = Column(Integer, nullable=False, server_default="0")
    importe = Column(Numeric(12, 2), nullable=False, server_default="0")
    final = Column(Integer, nullable=False, server_default="0")

# ══════════════════════════════════════════════════════════
# Movimientos
# ══════════════════════════════════════════════════════════
class Movimiento(Base):
    __tablename__ = "movimiento"
    id_movimiento = Column(Integer, primary_key=True)
    tipo = Column(String(20), nullable=False)
    cantidad = Column(Integer, nullable=False)
    motivo = Column(String(200), nullable=True)
    fecha_hora = Column(DateTime, nullable=False, server_default=func.now())
    id_producto = Column(Integer, ForeignKey("producto.id_producto"), nullable=False)
    id_almacen = Column(Integer, ForeignKey("almacen.id_almacen"), nullable=True)
    id_local = Column(Integer, ForeignKey("local.id_local"), nullable=True)
    id_detalle = Column(Integer, nullable=True)
    id_cierre = Column(Integer, nullable=True)

    __table_args__ = (
        CheckConstraint("cantidad > 0", name="movimiento_cantidad_check"),
        CheckConstraint(
            "tipo IN ('entrada','traslado','devolucion','baja','devolucion_cliente','baja_cliente')",
            name="movimiento_tipo_check",
        ),
        ForeignKeyConstraint(
            ["id_detalle", "id_cierre"],
            ["detalle_cierre.id_detalle", "detalle_cierre.id_cierre"],
            name="fk_movimiento_detalle",
            ondelete="CASCADE",
        ),
    )

# ══════════════════════════════════════════════════════════
# Alertas y Pagos
# ══════════════════════════════════════════════════════════
class Alerta(Base):
    __tablename__ = "alerta"
    id_alerta = Column(Integer, primary_key=True)
    mensaje = Column(Text, nullable=False)
    fecha = Column(DateTime, nullable=False, server_default=func.now())
    leida = Column(Boolean, nullable=False, server_default="false")
    cantidad_momento = Column(Integer, nullable=False)
    id_producto = Column(Integer, ForeignKey("producto.id_producto", ondelete="CASCADE"), nullable=False)
    id_estante = Column(Integer, nullable=True)
    id_local = Column(Integer, nullable=True)
    id_zona = Column(Integer, nullable=True)
    id_almacen = Column(Integer, nullable=True)

    __table_args__ = (
        ForeignKeyConstraint(
            ["id_estante", "id_local"],
            ["estante.id_estante", "estante.id_local"],
            name="fk_alerta_estante",
            ondelete="CASCADE",
        ),
        ForeignKeyConstraint(
            ["id_zona", "id_almacen"],
            ["zona_almacen.id_zona", "zona_almacen.id_almacen"],
            name="fk_alerta_zona",
            ondelete="CASCADE",
        ),
    )

class Pago(Base):
    __tablename__ = "pago"
    id_pago = Column(Integer, primary_key=True)
    fecha = Column(Date, nullable=False)
    salario_base = Column(Numeric(12, 2), nullable=False, server_default="0")
    comision = Column(Numeric(12, 2), nullable=False, server_default="0")
    monto = Column(Numeric(12, 2), nullable=False)
    periodo = Column(String(50), nullable=False)
    id_trabajador = Column(Integer, ForeignKey("trabajador.id_trabajador", ondelete="CASCADE"), nullable=False)

    __table_args__ = (
        CheckConstraint("monto > 0", name="pago_monto_check"),
    )
