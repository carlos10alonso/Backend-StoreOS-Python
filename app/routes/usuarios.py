from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from .. import models, database
from ..schemas.schemas import UsuarioCreate, UsuarioUpdate
from ..auth_utils import require_rol

router = APIRouter()

# Para listar usuarios también exigimos rol de admin
@router.get("/usuarios")
def listar_usuarios(
    db: Session = Depends(database.get_db), 
    user=Depends(require_rol("admin"))
):
    usuarios = db.query(models.Usuario).order_by(models.Usuario.id_usuario).all()
    return [{"id_usuario": u.id_usuario, "nombre": u.nombre, "rol": u.rol, "id_local": u.id_local, "id_almacen": u.id_almacen} for u in usuarios]

@router.post("/usuarios")
def crear_usuario(
    data: UsuarioCreate, 
    db: Session = Depends(database.get_db), 
    user=Depends(require_rol("admin"))
):
    if data.rol == "vendedor" and not data.id_local:
        raise HTTPException(400, "Los vendedores deben tener un local asignado")
    if data.rol == "almacenero" and not data.id_almacen:
        raise HTTPException(400, "Los almaceneros deben tener un almacén asignado")

    existe = db.query(models.Usuario).filter(func.lower(models.Usuario.nombre) == func.lower(data.nombre)).first()
    if existe:
        raise HTTPException(409, "Ya existe un usuario con ese nombre")

    nuevo = models.Usuario(
        nombre=data.nombre.strip(),
        contrasena=data.contrasena,
        rol=data.rol,
        id_local=data.id_local,
        id_almacen=data.id_almacen
    )
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_usuario": nuevo.id_usuario}

@router.put("/usuarios/{id_usuario}")
def editar_usuario(
    id_usuario: int, 
    data: UsuarioUpdate, 
    db: Session = Depends(database.get_db), 
    user=Depends(require_rol("admin"))
):
    u = db.query(models.Usuario).filter(models.Usuario.id_usuario == id_usuario).first()
    if not u: raise HTTPException(404, "Usuario no encontrado")
    
    u.nombre = data.nombre.strip()
    u.rol = data.rol
    if data.contrasena:
        u.contrasena = data.contrasena
        
    db.commit()
    return {"success": True}

@router.delete("/usuarios/{id_usuario}")
def eliminar_usuario(
    id_usuario: int, 
    db: Session = Depends(database.get_db), 
    user=Depends(require_rol("admin"))
):
    u_eliminar = db.query(models.Usuario).filter(models.Usuario.id_usuario == id_usuario).first()
    if not u_eliminar: raise HTTPException(404, "Usuario no encontrado")

    if u_eliminar.rol == "admin":
        total_admins = db.query(models.Usuario).filter(models.Usuario.rol == "admin").count()
        if total_admins <= 1:
            raise HTTPException(403, "No se puede eliminar al último administrador del sistema")

    try:
        db.delete(u_eliminar)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene ventas o cierres asociados")