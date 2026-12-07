from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import Optional
from datetime import date
from .. import models, database
from ..schemas.schemas import CierreCreate
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

# ── GET: Último cierre de un producto en un estante ──
@router.get("/cierres/ultimo")
def obtener_ultimo_cierre(
    id_producto: int,
    id_estante: int,
    id_local: int,
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    resultado = db.query(models.DetalleCierre.final).join(
        models.CierreTurno, models.CierreTurno.id_cierre == models.DetalleCierre.id_cierre
    ).filter(
        models.DetalleCierre.id_producto == id_producto,
        models.CierreTurno.id_estante == id_estante,
        models.CierreTurno.id_local == id_local
    ).order_by(models.CierreTurno.fecha.desc(), models.CierreTurno.id_cierre.desc()).first()

    if resultado:
        return {"final": resultado[0]}
    return {"final": None}

# ── GET: Ventas del día por producto ──
@router.get("/cierres/ventas-hoy")
def obtener_ventas_hoy(
    id_producto: int,
    id_estante: int,
    id_local: int,
    fecha: date,
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    total_vendido = db.query(func.coalesce(func.sum(models.DetalleVenta.cantidad), 0)).join(
        models.Venta, models.Venta.id_venta == models.DetalleVenta.id_venta
    ).join(
        models.Producto, models.Producto.id_producto == models.DetalleVenta.id_producto
    ).filter(
        models.DetalleVenta.id_producto == id_producto,
        models.Venta.fecha == fecha,
        models.Producto.id_estante == id_estante,
        models.Producto.id_local == id_local
    ).scalar()

    return {"total_vendido": total_vendido}

# ── GET: Listar cierres (por fecha o últimos 50) ──
@router.get("/cierres")
def listar_cierres(
    fecha: Optional[date] = None,
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    if fecha:
        return db.query(models.CierreTurno).filter(models.CierreTurno.fecha == fecha).order_by(models.CierreTurno.id_cierre).all()
    else:
        return db.query(models.CierreTurno).order_by(models.CierreTurno.id_cierre.desc()).limit(50).all()

# ── POST: Crear cierre con detalle ──
@router.post("/cierres")
def realizar_cierre(
    cierre: CierreCreate, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual)
):
    try:
        # 1. Insertar la cabecera del cierre
        nuevo_cierre = models.CierreTurno(
            fecha=cierre.fecha,
            hora=cierre.hora,
            tipo=cierre.tipo,
            total_final=cierre.total_final,
            id_usuario=cierre.id_usuario,
            id_estante=cierre.id_estante,
            id_local=cierre.id_local
        )
        db.add(nuevo_cierre)
        db.flush() # Para obtener el id_cierre

        # 2. Recorrer los detalles
        for item in cierre.detalle:
            # Insertar el detalle del cierre
            detalle = models.DetalleCierre(
                id_cierre=nuevo_cierre.id_cierre,
                id_producto=item.id_producto,
                inicio=item.inicio,
                entrada=item.entrada,
                traslado=item.traslado,
                ventas=item.ventas,
                bajas=item.bajas,
                total_disp=item.total_disp,
                importe=item.importe,
                final=item.final
            )
            db.add(detalle)

            # 3. Verificar si hay que generar alerta de stock
            producto = db.query(models.Producto).filter(models.Producto.id_producto == item.id_producto).first()
            if producto and item.final <= producto.cantidad_minima:
                nueva_alerta = models.Alerta(
                    mensaje=f"Stock mínimo alcanzado: {producto.nombre} quedó en {item.final}",
                    cantidad_momento=item.final,
                    id_producto=item.id_producto,
                    id_estante=cierre.id_estante,
                    id_local=cierre.id_local
                )
                db.add(nueva_alerta)

        # 4. Actualizar las ventas de ese día para asignarles este cierre
        db.query(models.Venta).filter(
            models.Venta.fecha == cierre.fecha,
            models.Venta.id_cierre == None
        ).update({"id_cierre": nuevo_cierre.id_cierre})

        db.commit()
        return {"success": True, "id_cierre": nuevo_cierre.id_cierre}

    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=f"Error al procesar el cierre: {str(e)}")