from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from .. import models, database
from ..schemas.schemas import LoginRequest, TokenResponse
from ..auth_utils import crear_token

router = APIRouter()

@router.post("/login", response_model=TokenResponse)
def login(credenciales: LoginRequest, db: Session = Depends(database.get_db)):
    # Buscamos igual que el PHP (case-insensitive) y validamos la contraseña
    usuario = db.query(models.Usuario).filter(
        func.lower(models.Usuario.nombre) == func.lower(credenciales.nombre),
        models.Usuario.contrasena == credenciales.contrasena
    ).first()

    if not usuario:
        raise HTTPException(status_code=401, detail="Credenciales incorrectas")

    # Generamos el token
    token = crear_token({"id_usuario": usuario.id_usuario, "rol": usuario.rol})

    return {
        "access_token": token,
        "token_type": "bearer",
        "usuario": {
            "id_usuario": usuario.id_usuario,
            "nombre": usuario.nombre,
            "rol": usuario.rol,
            "id_local": usuario.id_local,
            "id_almacen": usuario.id_almacen
        }
    }
