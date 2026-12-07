from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import Optional
from .. import models, database
from ..schemas.schemas import MovimientoCreate
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

@router.get("/movimientos")
def listar_movimientos(
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    return db.query(models.Movimiento).order_by(models.Movimiento.fecha_hora.desc()).all()

@router.post("/movimientos")
def registrar_movimiento(
    mov: MovimientoCreate, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    # 1. Obtener producto origen
    producto = db.query(models.Producto).filter(models.Producto.id_producto == mov.id_producto).first()
    if not producto:
        raise HTTPException(status_code=404, detail="Producto no encontrado")

    try:
        # ─── TRASLADO (Almacén -> Local) ───
        if mov.tipo == "traslado":
            if producto.cantidad < mov.cantidad:
                raise HTTPException(status_code=400, detail=f"No hay suficiente cantidad. Disponible: {producto.cantidad}")

            # 1. Restar del origen
            producto.cantidad -= mov.cantidad

            # 2. Buscar si ya existe en el estante/local destino (normalizando nombre a minúsculas)
            existente = db.query(models.Producto).filter(
                func.lower(models.Producto.nombre) == func.lower(producto.nombre),
                models.Producto.id_estante == mov.id_estante_destino,
                models.Producto.id_local == mov.id_local_destino
            ).first()

            if existente:
                existente.cantidad += mov.cantidad
            else:
                # Crear nuevo producto en el destino
                nuevo_destino = models.Producto(
                    nombre=producto.nombre,
                    precio_venta=producto.precio_venta,
                    precio_costo=producto.precio_costo,
                    cantidad=mov.cantidad,
                    cantidad_minima=producto.cantidad_minima,
                    id_categoria=producto.id_categoria,
                    id_estante=mov.id_estante_destino,
                    id_local=mov.id_local_destino
                )
                db.add(nuevo_destino)

        # ─── DEVOLUCIÓN (Local -> Almacén) ───
        elif mov.tipo == "devolucion":
            if producto.cantidad < mov.cantidad:
                raise HTTPException(status_code=400, detail=f"No hay suficiente cantidad. Disponible: {producto.cantidad}")

            # 1. Restar del origen
            producto.cantidad -= mov.cantidad

            # 2. Buscar en zona destino
            existente = db.query(models.Producto).filter(
                func.lower(models.Producto.nombre) == func.lower(producto.nombre),
                models.Producto.id_zona == mov.id_zona_destino
            ).first()

            if existente:
                existente.cantidad += mov.cantidad
            else:
                nuevo_destino = models.Producto(
                    nombre=producto.nombre,
                    precio_venta=producto.precio_venta,
                    precio_costo=producto.precio_costo,
                    cantidad=mov.cantidad,
                    cantidad_minima=producto.cantidad_minima,
                    id_categoria=producto.id_categoria,
                    id_zona=mov.id_zona_destino,
                    id_almacen=mov.id_almacen_destino
                )
                db.add(nuevo_destino)

        # ─── DEVOLUCIÓN DE CLIENTE (Suma al stock) ───
        elif mov.tipo == "devolucion_cliente":
            producto.cantidad += mov.cantidad

        # ─── BAJA DE CLIENTE (Solo registro, no toca stock) ───
        elif mov.tipo == "baja_cliente":
            pass # En tu PHP no hacía nada con el stock, solo registraba

        elif mov.tipo == "baja":
            # Implementación pendiente en tu PHP original, aquí la dejamos lista
            if producto.cantidad < mov.cantidad:
                raise HTTPException(status_code=400, detail="No hay suficiente cantidad para dar de baja")
            producto.cantidad -= mov.cantidad

        else:
            raise HTTPException(status_code=400, detail="Tipo de movimiento no válido")

        # ─── REGISTRAR EL MOVIMIENTO ───
        nuevo_mov = models.Movimiento(
            tipo=mov.tipo,
            cantidad=mov.cantidad,
            motivo=mov.motivo,
            id_producto=producto.id_producto,
            id_almacen=usuario_actual.id_almacen if mov.tipo == "traslado" else mov.id_almacen_destino,
            id_local=usuario_actual.id_local if mov.tipo == "devolucion" else mov.id_local_destino
        )
        db.add(nuevo_mov)
        db.commit()

        return {"success": True, "mensaje": "Movimiento registrado correctamente"}

    except HTTPException:
        db.rollback()
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=f"Error al procesar movimiento: {str(e)}")