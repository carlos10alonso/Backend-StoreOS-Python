from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, database
from ..schemas.schemas import AlertaUpdate
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

@router.get("/alertas")
def listar_alertas(db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    return db.query(models.Alerta).order_by(models.Alerta.fecha.desc()).all()

@router.put("/alertas/leer")
def marcar_leida(data: AlertaUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    alerta = db.query(models.Alerta).filter(models.Alerta.id_alerta == data.id_alerta).first()
    if not alerta: raise HTTPException(404, "Alerta no encontrada")
    alerta.leida = True
    db.commit()
    return {"success": True}