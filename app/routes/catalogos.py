from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from .. import models, database
from ..schemas.schemas import (
    AlmacenCreate, AlmacenUpdate,
    LocalCreate, LocalUpdate,
    CategoriaCreate, CategoriaUpdate,
    ZonaCreate, ZonaUpdate,
    EstanteCreate, EstanteUpdate
)
from ..auth_utils import obtener_usuario_actual

router = APIRouter()

# ══════════════════════════════════════════════════════════
# ALMACENES
# ══════════════════════════════════════════════════════════
@router.get("/almacenes")
def listar_almacenes(db: Session = Depends(database.get_db)):
    return db.query(models.Almacen).order_by(models.Almacen.id_almacen).all()

@router.post("/almacenes")
def crear_almacen(data: AlmacenCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nuevo = models.Almacen(nombre=data.nombre.strip())
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_almacen": nuevo.id_almacen}

@router.put("/almacenes/{id_almacen}")
def editar_almacen(id_almacen: int, data: AlmacenUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    alm = db.query(models.Almacen).filter(models.Almacen.id_almacen == id_almacen).first()
    if not alm: raise HTTPException(404, "Almacén no encontrado")
    alm.nombre = data.nombre.strip()
    db.commit()
    return {"success": True}

@router.delete("/almacenes/{id_almacen}")
def eliminar_almacen(id_almacen: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    alm = db.query(models.Almacen).filter(models.Almacen.id_almacen == id_almacen).first()
    if not alm: raise HTTPException(404, "Almacén no encontrado")
    try:
        db.delete(alm)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene dependencias (zonas, productos, usuarios)")

# ══════════════════════════════════════════════════════════
# LOCALES
# ══════════════════════════════════════════════════════════
@router.get("/locales")
def listar_locales(db: Session = Depends(database.get_db)):
    return db.query(models.Local).order_by(models.Local.id_local).all()

@router.post("/locales")
def crear_local(data: LocalCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nuevo = models.Local(nombre=data.nombre.strip())
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_local": nuevo.id_local}

@router.put("/locales/{id_local}")
def editar_local(id_local: int, data: LocalUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    loc = db.query(models.Local).filter(models.Local.id_local == id_local).first()
    if not loc: raise HTTPException(404, "Local no encontrado")
    loc.nombre = data.nombre.strip()
    db.commit()
    return {"success": True}

@router.delete("/locales/{id_local}")
def eliminar_local(id_local: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    loc = db.query(models.Local).filter(models.Local.id_local == id_local).first()
    if not loc: raise HTTPException(404, "Local no encontrado")
    try:
        db.delete(loc)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene dependencias (estantes, trabajadores, usuarios)")

# ══════════════════════════════════════════════════════════
# CATEGORIAS
# ══════════════════════════════════════════════════════════
@router.get("/categorias")
def listar_categorias(db: Session = Depends(database.get_db)):
    return db.query(models.Categoria).order_by(models.Categoria.id_categoria).all()

@router.post("/categorias")
def crear_categoria(data: CategoriaCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nuevo = models.Categoria(nombre=data.nombre.strip())
    db.add(nuevo)
    try:
        db.commit()
        return {"success": True, "id_categoria": nuevo.id_categoria}
    except Exception:
        db.rollback()
        raise HTTPException(409, "La categoría ya existe")

@router.put("/categorias/{id_categoria}")
def editar_categoria(id_categoria: int, data: CategoriaUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    cat = db.query(models.Categoria).filter(models.Categoria.id_categoria == id_categoria).first()
    if not cat: raise HTTPException(404, "Categoría no encontrada")
    cat.nombre = data.nombre.strip()
    db.commit()
    return {"success": True}

@router.delete("/categorias/{id_categoria}")
def eliminar_categoria(id_categoria: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    cat = db.query(models.Categoria).filter(models.Categoria.id_categoria == id_categoria).first()
    if not cat: raise HTTPException(404, "Categoría no encontrada")
    try:
        db.delete(cat)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene productos asociados")

# ══════════════════════════════════════════════════════════
# ZONAS DE ALMACÉN
# ══════════════════════════════════════════════════════════
@router.get("/zonas")
def listar_zonas(db: Session = Depends(database.get_db)):
    return db.query(models.ZonaAlmacen).order_by(models.ZonaAlmacen.id_almacen, models.ZonaAlmacen.id_zona).all()

@router.post("/zonas")
def crear_zona(data: ZonaCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nueva = models.ZonaAlmacen(id_almacen=data.id_almacen, nombre=data.nombre.strip())
    db.add(nueva)
    db.commit()
    return {"success": True, "id_zona": nueva.id_zona}

@router.put("/zonas/{id_zona}")
def editar_zona(id_zona: int, data: ZonaUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    zona = db.query(models.ZonaAlmacen).filter(models.ZonaAlmacen.id_zona == id_zona, models.ZonaAlmacen.id_almacen == data.id_almacen).first()
    if not zona: raise HTTPException(404, "Zona no encontrada")
    zona.nombre = data.nombre.strip()
    db.commit()
    return {"success": True}

@router.delete("/zonas/{id_zona}")
def eliminar_zona(id_zona: int, id_almacen: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    zona = db.query(models.ZonaAlmacen).filter(models.ZonaAlmacen.id_zona == id_zona, models.ZonaAlmacen.id_almacen == id_almacen).first()
    if not zona: raise HTTPException(404, "Zona no encontrada")
    try:
        db.delete(zona)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene productos o alertas asociadas")

# ══════════════════════════════════════════════════════════
# ESTANTES
# ══════════════════════════════════════════════════════════
@router.get("/estantes")
def listar_estantes(db: Session = Depends(database.get_db)):
    return db.query(models.Estante).order_by(models.Estante.id_local, models.Estante.id_estante).all()

@router.post("/estantes")
def crear_estante(data: EstanteCreate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    nuevo = models.Estante(id_local=data.id_local, nombre=data.nombre.strip())
    db.add(nuevo)
    db.commit()
    return {"success": True, "id_estante": nuevo.id_estante}

@router.put("/estantes/{id_estante}")
def editar_estante(id_estante: int, data: EstanteUpdate, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    est = db.query(models.Estante).filter(models.Estante.id_estante == id_estante, models.Estante.id_local == data.id_local).first()
    if not est: raise HTTPException(404, "Estante no encontrado")
    est.nombre = data.nombre.strip()
    db.commit()
    return {"success": True}

@router.delete("/estantes/{id_estante}")
def eliminar_estante(id_estante: int, id_local: int, db: Session = Depends(database.get_db), user=Depends(obtener_usuario_actual)):
    est = db.query(models.Estante).filter(models.Estante.id_estante == id_estante, models.Estante.id_local == id_local).first()
    if not est: raise HTTPException(404, "Estante no encontrado")
    try:
        db.delete(est)
        db.commit()
        return {"success": True}
    except Exception:
        db.rollback()
        raise HTTPException(409, "No se puede eliminar: tiene productos o cierres asociados")