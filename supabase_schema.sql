-- ================================================================
-- SECUREVAULT — Schema para Supabase
-- Ejecuta esto en: Supabase → SQL Editor → New Query → Run
-- ================================================================

-- Tabla de usuarios del sistema
CREATE TABLE IF NOT EXISTS usuarios (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  nombre      TEXT NOT NULL,
  email       TEXT UNIQUE NOT NULL,
  password    TEXT NOT NULL,          -- En producción usa bcrypt; aquí texto plano para demo
  telefono    TEXT,                   -- Formato: +51XXXXXXXXX
  activo      BOOLEAN DEFAULT TRUE,
  creado_en   TIMESTAMPTZ DEFAULT NOW()
);

-- Tabla de códigos OTP (se borran automáticamente al usarse o expirar)
CREATE TABLE IF NOT EXISTS otp_codes (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  usuario_id  UUID REFERENCES usuarios(id) ON DELETE CASCADE,
  codigo      TEXT NOT NULL,
  metodo      TEXT CHECK (metodo IN ('sms','email')),
  usado       BOOLEAN DEFAULT FALSE,
  expira_en   TIMESTAMPTZ NOT NULL,
  creado_en   TIMESTAMPTZ DEFAULT NOW()
);

-- Índice para búsquedas rápidas por usuario
CREATE INDEX IF NOT EXISTS idx_otp_usuario ON otp_codes(usuario_id);

-- ================================================================
-- USUARIOS DE PRUEBA — cámbialo por tus datos reales
-- ================================================================
INSERT INTO usuarios (nombre, email, password, telefono) VALUES
  ('Juan Pérez',    'juan@empresa.com',   'pass123', '+51987654321'),
  ('María García',  'maria@empresa.com',  'pass123', '+51912345678'),
  ('Carlos López',  'carlos@empresa.com', 'pass123', '+51998765432'),
  ('Ana Torres',    'ana@empresa.com',    'pass456', '+51955443322')
ON CONFLICT (email) DO NOTHING;

-- ================================================================
-- Row Level Security (RLS) — solo el backend puede leer/escribir
-- ================================================================
ALTER TABLE usuarios   ENABLE ROW LEVEL SECURITY;
ALTER TABLE otp_codes  ENABLE ROW LEVEL SECURITY;

-- Permite acceso solo con service_role key (tu backend)
CREATE POLICY "solo_backend_usuarios"  ON usuarios  FOR ALL USING (auth.role() = 'service_role');
CREATE POLICY "solo_backend_otp"       ON otp_codes FOR ALL USING (auth.role() = 'service_role');
