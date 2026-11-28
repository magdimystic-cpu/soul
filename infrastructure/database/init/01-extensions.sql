-- Runs once, on first start of an empty PostgreSQL volume (Docker Compose).
-- Extensions planned for later phases (case-insensitive usernames, fuzzy search).
CREATE EXTENSION IF NOT EXISTS citext;
CREATE EXTENSION IF NOT EXISTS pg_trgm;
