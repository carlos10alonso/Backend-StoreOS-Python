from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from .. import models, database
from ..schemas.schemas import PagoCreate
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

@router.get("/pagos")
def listar_pagos(db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    return db.query(models.Pago).order_by(models.Pago.id_pago.desc()).all()

@router.get("/pagos/calcular")
def calcular_pago_sugerido(id_trabajador: int, periodo: str, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    trab = db.query(models.Trabajador).filter(models.Trabajador.id_trabajador == id_trabajador).first()
    if not trab: raise HTTPException(404, "Trabajador no encontrado")

    # Sumar comisiones de las ventas del mes
    comisiones = db.query(func.coalesce(func.sum(models.Venta.comision), 0)).join(
        models.Trabajador, models.Trabajador.id_usuario == models.Venta.id_usuario
    ).filter(
        models.Trabajador.id_trabajador == id_trabajador,
        func.to_char(models.Venta.fecha, 'YYYY-MM') == periodo
    ).scalar()

    return {
        "salario_base": float(trab.salario_base),
        "comision": float(comisiones),
        "total": float(trab.salario_base) + float(comisiones)
    }

@router.post("/pagos")
def crear_pago(data: PagoCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nuevo = models.Pago(**data.model_dump())
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_pago": nuevo.id_pago}