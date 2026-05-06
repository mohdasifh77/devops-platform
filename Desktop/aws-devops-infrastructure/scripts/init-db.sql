-- ==============================================================
-- init-db.sql — Database Schema
-- Runs automatically on first RDS/Docker MySQL startup
-- ==============================================================

CREATE DATABASE IF NOT EXISTS appdb CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE appdb;

-- Items table
CREATE TABLE IF NOT EXISTS items (
  id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(255) NOT NULL,
  description TEXT,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed data for dev
INSERT INTO items (name, description) VALUES
  ('Sample Item 1', 'First seed item for dev environment'),
  ('Sample Item 2', 'Second seed item for dev environment'),
  ('Sample Item 3', 'Third seed item for dev environment');

-- Audit log table
CREATE TABLE IF NOT EXISTS audit_log (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  table_name VARCHAR(100) NOT NULL,
  action     ENUM('INSERT','UPDATE','DELETE') NOT NULL,
  record_id  INT UNSIGNED NOT NULL,
  changed_by VARCHAR(100) DEFAULT 'system',
  changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_table_action (table_name, action),
  INDEX idx_changed_at (changed_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
