from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, database
from ..schemas.schemas import TrabajadorCreate, TrabajadorUpdate
from ..auth_utils import obtener_usuario_actual
import re

router = APIRouter()

@router.get("/trabajadores")
def listar_trabajadores(db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    return db.query(models.Trabajador).order_by(models.Trabajador.id_trabajador).all()

@router.post("/trabajadores")
def crear_trabajador(data: TrabajadorCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    if not re.match(r'^\d{11}$', data.carnet_identidad):
        raise HTTPException(400, "El carnet de identidad debe tener 11 dígitos numéricos")
        
    existe = db.query(models.Trabajador).filter(models.Trabajador.carnet_identidad == data.carnet_identidad).first()
    if existe: raise HTTPException(409, "La cédula ya está registrada")

    nuevo = models.Trabajador(**data.model_dump(), nombre=data.nombre.strip(), carnet_identidad=data.carnet_identidad.strip())
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_trabajador": nuevo.id_trabajador}

@router.put("/trabajadores/{id_trabajador}")
def editar_trabajador(id_trabajador: int, data: TrabajadorUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    if not re.match(r'^\d{11}$', data.carnet_identidad):
        raise HTTPException(400, "El carnet de identidad debe tener 11 dígitos numéricos")
        
    t = db.query(models.Trabajador).filter(models.Trabajador.id_trabajador == id_trabajador).first()
    if not t: raise HTTPException(404, "Trabajador no encontrado")
    
    t.nombre = data.nombre.strip()
    t.carnet_identidad = data.carnet_identidad.strip()
    t.cargo = data.cargo.strip()
    t.tipo_pago = data.tipo_pago
    t.salario_base = data.salario_base
    t.porcentaje_comision = data.porcentaje_comision
    t.id_local = data.id_local
    t.id_usuario = data.id_usuario
    
    db.commit()
    return {"success": True}

@router.delete("/trabajadores/{id_trabajador}")
def eliminar_trabajador(id_trabajador: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    t = db.query(models.Trabajador).filter(models.Trabajador.id_trabajador == id_trabajador).first()
    if not t: raise HTTPException(404, "Trabajador no encontrado")
    try:
        db.delete(t)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene pagos asociados")