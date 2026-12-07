from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from typing import Optional
from .. import models, database
from ..schemas.schemas import ProductoCreate, ProductoUpdate, ProductoAddStock
from ..auth_utils import obtener_usuario_actual, require_rol

router = APIRouter()

@router.get("/productos")
def listar_productos(
    id_zona: Optional[int] = None, 
    id_estante: Optional[int] = None, 
    id_local: Optional[int] = None,
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(obtener_usuario_actual) # Protegido para cualquier logueado
):
    query = db.query(models.Producto)
    
    if id_estante is not None and id_local is not None:
        query = query.filter(models.Producto.id_estante == id_estante, models.Producto.id_local == id_local)
    elif id_zona is not None:
        query = query.filter(models.Producto.id_zona == id_zona)
        
    return query.order_by(models.Producto.id_producto).all()

@router.post("/productos")
def crear_producto(
    producto: ProductoCreate, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(require_rol("admin", "almacenero")) # SOLO ADMIN O ALMACENERO
):
    if producto.cantidad < producto.cantidad_minima:
        raise HTTPException(status_code=400, detail="La cantidad debe ser mayor o igual a la cantidad mínima")

    existe = db.query(models.Producto).filter(
        func.lower(models.Producto.nombre) == func.lower(producto.nombre),
        models.Producto.id_estante == producto.id_estante,
        models.Producto.id_local == producto.id_local
    ).first()

    if existe:
        raise HTTPException(status_code=409, detail="Ya existe un producto con ese nombre en esta ubicación")

    nuevo_prod = models.Producto(**producto.model_dump())
    db.add(nuevo_prod)
    db.commit()
    db.refresh(nuevo_prod)
    return {"success": True, "id_producto": nuevo_prod.id_producto}

@router.put("/productos/{id_producto}")
def editar_producto(
    id_producto: int, 
    producto: ProductoUpdate, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(require_rol("admin", "almacenero")) # SOLO ADMIN O ALMACENERO
):
    prod_db = db.query(models.Producto).filter(models.Producto.id_producto == id_producto).first()
    if not prod_db:
        raise HTTPException(status_code=404, detail="Producto no encontrado")

    prod_db.nombre = producto.nombre.strip()
    prod_db.precio_venta = producto.precio_venta
    prod_db.precio_costo = producto.precio_costo
    prod_db.cantidad_minima = producto.cantidad_minima
    prod_db.id_categoria = producto.id_categoria

    db.commit()
    return {"success": True}

@router.patch("/productos/{id_producto}/stock")
def agregar_stock(
    id_producto: int, 
    stock: ProductoAddStock, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(require_rol("admin", "almacenero")) # SOLO ADMIN O ALMACENERO
):
    prod_db = db.query(models.Producto).filter(models.Producto.id_producto == id_producto).first()
    if not prod_db:
        raise HTTPException(status_code=404, detail="Producto no encontrado")

    prod_db.cantidad += stock.cantidad_agregar
    db.commit()
    return {"success": True, "cantidad_nueva": prod_db.cantidad}

@router.delete("/productos/{id_producto}")
def eliminar_producto(
    id_producto: int, 
    db: Session = Depends(database.get_db),
    usuario_actual: models.Usuario = Depends(require_rol("admin")) # SOLO ADMIN
):
    prod_db = db.query(models.Producto).filter(models.Producto.id_producto == id_producto).first()
    if not prod_db:
        raise HTTPException(status_code=404, detail="Producto no encontrado")

    try:
        db.delete(prod_db)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(status_code=409, detail="No se puede eliminar: tiene dependencias")