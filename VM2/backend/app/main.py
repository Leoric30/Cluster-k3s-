"""API del laboratorio. Corre en VM2 (backend-vm) y guarda notas en PostgreSQL."""
import os
import socket
from contextlib import asynccontextmanager

import psycopg
from fastapi import FastAPI, HTTPException, Request, Response
from fastapi.responses import JSONResponse
from psycopg_pool import PoolTimeout
from pydantic import BaseModel, Field

from .db import db_info, pool

APP_VERSION = os.getenv("APP_VERSION", "dev")
POD_NAME = os.getenv("POD_NAME", socket.gethostname())


def identidad() -> dict:
    return {
        "pod": POD_NAME,
        "nodo": os.getenv("NODE_NAME", "desconocido"),
        "ip": os.getenv("POD_IP", ""),
        "version": APP_VERSION,
    }


@asynccontextmanager
async def lifespan(_app: FastAPI):
    pool.open(wait=False)
    yield
    pool.close()


app = FastAPI(
    title="Cluster Lab · Backend",
    version=APP_VERSION,
    lifespan=lifespan,
    docs_url="/api/docs",
    openapi_url="/api/openapi.json",
    redoc_url=None,
)


@app.exception_handler(PoolTimeout)
@app.exception_handler(psycopg.OperationalError)
async def bd_no_disponible(_req: Request, exc: Exception):
    return JSONResponse(status_code=503, content={"detail": f"Base de datos no disponible: {exc}"})


class NotaIn(BaseModel):
    texto: str = Field(min_length=1, max_length=280)


@app.get("/api/health", tags=["probes"])
def health():
    """Liveness: el proceso responde (no toca la BD)."""
    return {"status": "ok", **identidad()}


@app.get("/api/ready", tags=["probes"])
def ready(response: Response):
    """Readiness: solo recibe tráfico si llega a PostgreSQL."""
    try:
        with pool.connection(timeout=2) as conn:
            conn.execute("SELECT 1")
        return {"status": "ready"}
    except Exception as exc:  # noqa: BLE001
        response.status_code = 503
        return {"status": "db-no-disponible", "detalle": str(exc)}


@app.get("/api/info", tags=["info"])
def info():
    return {**identidad(), "db": db_info()}


@app.get("/api/notas", tags=["notas"])
def listar_notas():
    with pool.connection(timeout=5) as conn:
        return conn.execute(
            "SELECT id, texto, creada_por, creada_en FROM notas ORDER BY id DESC LIMIT 50"
        ).fetchall()


@app.post("/api/notas", status_code=201, tags=["notas"])
def crear_nota(nota: NotaIn):
    with pool.connection(timeout=5) as conn:
        return conn.execute(
            "INSERT INTO notas (texto, creada_por) VALUES (%s, %s) "
            "RETURNING id, texto, creada_por, creada_en",
            (nota.texto, POD_NAME),
        ).fetchone()


@app.delete("/api/notas/{nota_id}", status_code=204, tags=["notas"])
def borrar_nota(nota_id: int):
    with pool.connection(timeout=5) as conn:
        cur = conn.execute("DELETE FROM notas WHERE id = %s", (nota_id,))
        if cur.rowcount == 0:
            raise HTTPException(status_code=404, detail="Nota no encontrada")
    return Response(status_code=204)
