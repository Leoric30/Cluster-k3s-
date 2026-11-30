"""Conexión a PostgreSQL (pool de conexiones psycopg 3)."""
import os

from psycopg.conninfo import make_conninfo
from psycopg.rows import dict_row
from psycopg_pool import ConnectionPool

DB_HOST = os.getenv("DB_HOST", "postgres")

CONNINFO = make_conninfo(
    host=DB_HOST,
    port=os.getenv("DB_PORT", "5432"),
    dbname=os.getenv("DB_NAME", "labdb"),
    user=os.getenv("DB_USER", "lab"),
    password=os.getenv("DB_PASSWORD", ""),
    connect_timeout="3",
    application_name="lab-backend",
)

# open=False: se abre en el arranque de la app (lifespan). Si la BD aún no está lista,
# el pool reintenta en segundo plano y /api/ready responde 503 mientras tanto.
pool = ConnectionPool(
    CONNINFO,
    min_size=1,
    max_size=5,
    open=False,
    kwargs={"row_factory": dict_row, "autocommit": True},
)


def db_info() -> dict:
    """Datos del servidor PostgreSQL al que estamos conectados."""
    try:
        with pool.connection(timeout=2) as conn:
            version = conn.execute("SHOW server_version").fetchone()["server_version"]
            ip = conn.execute("SELECT host(inet_server_addr()) AS ip").fetchone()["ip"]
            notas = conn.execute("SELECT count(*) AS n FROM notas").fetchone()["n"]
        return {"ok": True, "host": DB_HOST, "ip_servidor": ip, "version": version, "notas": notas}
    except Exception as exc:  # noqa: BLE001 - se reporta tal cual al frontend
        return {"ok": False, "host": DB_HOST, "error": str(exc)}
