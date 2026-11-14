-- PostgreSQL / Supabase Schema for Bus Management System
-- Migration: initial_bus_management_schema

-- 1. Create users table
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    college_id TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('passenger', 'driver')),
    name TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 2. Create buses table
CREATE TABLE IF NOT EXISTS buses (
    id BIGSERIAL PRIMARY KEY,
    bus_number TEXT UNIQUE NOT NULL,
    driver_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    capacity INTEGER DEFAULT 40
);

-- 3. Create routes table
CREATE TABLE IF NOT EXISTS routes (
    id BIGSERIAL PRIMARY KEY,
    driver_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    bus_id BIGINT REFERENCES buses(id) ON DELETE SET NULL,
    name TEXT,
    is_active INTEGER DEFAULT 1,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 4. Create stops table
CREATE TABLE IF NOT EXISTS stops (
    id BIGSERIAL PRIMARY KEY,
    route_id BIGINT REFERENCES routes(id) ON DELETE CASCADE,
    stop_name TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    stop_order INTEGER NOT NULL
);

-- 5. Create live_location table
CREATE TABLE IF NOT EXISTS live_location (
    id BIGSERIAL PRIMARY KEY,
    driver_id BIGINT UNIQUE REFERENCES users(id) ON DELETE CASCADE,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 6. Create route_templates table
CREATE TABLE IF NOT EXISTS route_templates (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    bus_number TEXT DEFAULT 'BUS-01'
);

-- 7. Create template_stops table
CREATE TABLE IF NOT EXISTS template_stops (
    id BIGSERIAL PRIMARY KEY,
    template_id BIGINT REFERENCES route_templates(id) ON DELETE CASCADE,
    stop_name TEXT NOT NULL,
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    stop_order INTEGER NOT NULL
);

-- 8. Create sessions table
CREATE TABLE IF NOT EXISTS sessions (
    token TEXT PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMPTZ NOT NULL
);

-- Performance Indexes
CREATE INDEX IF NOT EXISTS idx_users_college_id ON users(college_id);
CREATE INDEX IF NOT EXISTS idx_buses_driver_id ON buses(driver_id);
CREATE INDEX IF NOT EXISTS idx_routes_driver_id ON routes(driver_id);
CREATE INDEX IF NOT EXISTS idx_routes_bus_id ON routes(bus_id);
CREATE INDEX IF NOT EXISTS idx_routes_is_active ON routes(is_active);
CREATE INDEX IF NOT EXISTS idx_stops_route_id ON stops(route_id);
CREATE INDEX IF NOT EXISTS idx_stops_route_order ON stops(route_id, stop_order);
CREATE INDEX IF NOT EXISTS idx_live_location_driver_id ON live_location(driver_id);
CREATE INDEX IF NOT EXISTS idx_template_stops_template_id ON template_stops(template_id);
CREATE INDEX IF NOT EXISTS idx_template_stops_order ON template_stops(template_id, stop_order);
CREATE INDEX IF NOT EXISTS idx_sessions_user_id ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_token ON sessions(token);
CREATE INDEX IF NOT EXISTS idx_sessions_expires_at ON sessions(expires_at);

-- Grants
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL TABLES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated, service_role;
GRANT ALL ON ALL ROUTINES IN SCHEMA public TO anon, authenticated, service_role;

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON ROUTINES TO anon, authenticated, service_role;

-- Row Level Security (RLS)
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE buses ENABLE ROW LEVEL SECURITY;
ALTER TABLE routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE stops ENABLE ROW LEVEL SECURITY;
ALTER TABLE live_location ENABLE ROW LEVEL SECURITY;
ALTER TABLE route_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE template_stops ENABLE ROW LEVEL SECURITY;
ALTER TABLE sessions ENABLE ROW LEVEL SECURITY;

-- RLS Policies: Authenticated & Service Role Access
CREATE POLICY "Allow authenticated service full access on users" ON users FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on buses" ON buses FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on routes" ON routes FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on stops" ON stops FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on live_location" ON live_location FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on route_templates" ON route_templates FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on template_stops" ON template_stops FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);
CREATE POLICY "Allow authenticated service full access on sessions" ON sessions FOR ALL TO authenticated, service_role USING (true) WITH CHECK (true);

-- RLS Policies: Anon Read Access for Public Data
CREATE POLICY "Allow anon read on buses" ON buses FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read on routes" ON routes FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read on stops" ON stops FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read on live_location" ON live_location FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read on route_templates" ON route_templates FOR SELECT TO anon USING (true);
CREATE POLICY "Allow anon read on template_stops" ON template_stops FOR SELECT TO anon USING (true);
