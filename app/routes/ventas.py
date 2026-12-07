from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from typing import Optional
from datetime import date
from .. import models, database
from ..schemas.schemas import VentaCreate
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

@router.get("/ventas")
def listar_ventas(
    fecha: Optional[date] = None,
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    if fecha:
        resultados = db.query(
            models.Venta.id_venta,
            models.Venta.fecha,
            models.Venta.hora,
            models.Producto.nombre.label("producto_nombre"),
            models.DetalleVenta.cantidad,
            models.DetalleVenta.precio_unitario.label("precio_venta"),
            models.Producto.precio_costo,
            models.DetalleVenta.importe,
            (models.DetalleVenta.precio_unitario - models.Producto.precio_costo).label("ganancia_unitaria"),
            ((models.DetalleVenta.precio_unitario - models.Producto.precio_costo) * models.DetalleVenta.cantidad).label("ganancia_total")
        ).join(
            models.DetalleVenta, models.DetalleVenta.id_venta == models.Venta.id_venta
        ).join(
            models.Producto, models.Producto.id_producto == models.DetalleVenta.id_producto
        ).filter(models.Venta.fecha == fecha).all()
        
        return resultados
    else:
        return db.query(models.Venta).order_by(models.Venta.id_venta.desc()).limit(50).all()

@router.post("/ventas")
def registrar_venta(
    venta: VentaCreate, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual) # Protegido
):
    try:
        trabajador = db.query(models.Trabajador).filter(models.Trabajador.id_usuario == venta.id_usuario).first()
        comision = 0
        if trabajador and trabajador.porcentaje_comision > 0:
            comision = float(venta.total) * (float(trabajador.porcentaje_comision) / 100)

        for item in venta.detalle:
            producto = db.query(models.Producto).filter(models.Producto.id_producto == item.id_producto).first()
            if not producto:
                raise HTTPException(status_code=404, detail=f"Producto ID {item.id_producto} no encontrado")
            
            if producto.cantidad < item.cantidad:
                raise HTTPException(
                    status_code=400, 
                    detail=f"Stock insuficiente de '{producto.nombre}'. Disponible: {producto.cantidad}"
                )

        nueva_venta = models.Venta(
            fecha=venta.fecha,
            hora=venta.hora,
            total=venta.total,
            comision=comision,
            id_usuario=venta.id_usuario,
            id_cierre=None
        )
        db.add(nueva_venta)
        db.flush()

        for item in venta.detalle:
            producto = db.query(models.Producto).filter(models.Producto.id_producto == item.id_producto).first()
            precio_unitario = producto.precio_venta
            importe = precio_unitario * item.cantidad
            
            detalle = models.DetalleVenta(
                id_venta=nueva_venta.id_venta,
                id_producto=item.id_producto,
                cantidad=item.cantidad,
                precio_unitario=precio_unitario,
                importe=importe
            )
            db.add(detalle)
            producto.cantidad -= item.cantidad

        db.commit()
        
        return {
            "success": True, 
            "id_venta": nueva_venta.id_venta,
            "comision_calculada": comision
        }

    except HTTPException:
        db.rollback()
        raise
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))