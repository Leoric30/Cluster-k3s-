-- Se ejecuta UNA sola vez, cuando PostgreSQL inicializa un volumen vacío.
-- Kubernetes lo monta en /docker-entrypoint-initdb.d desde el ConfigMap "postgres-init".
CREATE TABLE IF NOT EXISTS notas (
    id          SERIAL PRIMARY KEY,
    texto       VARCHAR(280) NOT NULL,
    creada_por  VARCHAR(120) NOT NULL DEFAULT 'init.sql',
    creada_en   TIMESTAMPTZ  NOT NULL DEFAULT now()
);

INSERT INTO notas (texto) VALUES
    ('Hola desde PostgreSQL en backend-vm (192.168.56.11)'),
    ('Esta nota la creó init.sql al inicializar la base');
