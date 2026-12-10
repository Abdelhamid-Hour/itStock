-- ITStock Supabase PostgreSQL Schema (Minimal DB-only setup, no Auth)
-- Run this script once in the Supabase SQL Editor.

CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS equipments (
  id TEXT PRIMARY KEY,
  reference TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  condition TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS assignments (
  id TEXT PRIMARY KEY,
  equipment_id TEXT NOT NULL REFERENCES equipments(id) ON DELETE CASCADE,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  start_date TIMESTAMPTZ NOT NULL,
  end_date TIMESTAMPTZ NULL
);

-- Enforce data integrity at DB level: at most one active assignment per equipment.
CREATE UNIQUE INDEX IF NOT EXISTS one_active_assignment_per_equipment
  ON assignments (equipment_id)
  WHERE end_date IS NULL;

-- Disable RLS for frictionless academic demo without login screen.
ALTER TABLE users DISABLE ROW LEVEL SECURITY;
ALTER TABLE equipments DISABLE ROW LEVEL SECURITY;
ALTER TABLE assignments DISABLE ROW LEVEL SECURITY;

-- Fictional demonstration seed rows (PDF Section 10).
INSERT INTO users (id, name) VALUES
  ('U01', 'Sara El Amrani'),
  ('U02', 'Yassine Bennani'),
  ('U03', 'Amine Tazi'),
  ('U04', 'Nadia Chraibi')
ON CONFLICT (id) DO NOTHING;

INSERT INTO equipments (id, reference, name, category, condition) VALUES
  ('E01', 'IT-PC-001', 'ThinkPad T14', 'PC Portable', 'Bon état'),
  ('E02', 'IT-PC-002', 'Dell Latitude 5540', 'PC Portable', 'Usagé'),
  ('E03', 'IT-MON-001', 'Dell UltraSharp 27"', 'Écran', 'Bon état'),
  ('E04', 'IT-SRV-001', 'ProLiant DL380', 'Serveur', 'En maintenance'),
  ('E05', 'IT-IMP-001', 'HP LaserJet Pro', 'Imprimante', 'Bon état'),
  ('E06', 'IT-NET-001', 'Switch Cisco 24P', 'Réseau', 'Usagé')
ON CONFLICT (id) DO NOTHING;

INSERT INTO assignments (id, equipment_id, user_id, start_date, end_date) VALUES
  ('A01', 'E01', 'U01', '2026-12-01T00:00:00Z', NULL),
  ('A02', 'E03', 'U02', '2026-11-10T00:00:00Z', '2026-11-25T00:00:00Z')
ON CONFLICT (id) DO NOTHING;
