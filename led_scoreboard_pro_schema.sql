PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS users (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  username TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  role TEXT NOT NULL CHECK (role IN ('admin', 'operator')),
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS teams (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  logo_path TEXT,
  primary_color TEXT,
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1))
);

CREATE TABLE IF NOT EXISTS sponsors (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  logo_path TEXT,
  url TEXT,
  display_time_seconds INTEGER NOT NULL DEFAULT 10 CHECK (display_time_seconds > 0),
  transition_effect TEXT NOT NULL CHECK (transition_effect IN ('fade', 'slide', 'zoom')),
  side TEXT NOT NULL CHECK (side IN ('left', 'right')),
  active INTEGER NOT NULL DEFAULT 1 CHECK (active IN (0, 1))
);

CREATE TABLE IF NOT EXISTS events (
  id INTEGER PRIMARY KEY,
  public_id TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  start_datetime TEXT NOT NULL,
  end_datetime TEXT,
  team_a_id INTEGER NOT NULL,
  team_b_id INTEGER NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('draft', 'operating', 'finished')),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (team_a_id) REFERENCES teams(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  FOREIGN KEY (team_b_id) REFERENCES teams(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CHECK (team_a_id <> team_b_id)
);

CREATE TABLE IF NOT EXISTS event_config (
  id INTEGER PRIMARY KEY,
  event_id INTEGER NOT NULL UNIQUE,
  background_type TEXT NOT NULL CHECK (background_type IN ('color', 'image', 'gif', 'video')),
  background_value TEXT,
  scoreboard_font_color TEXT,
  scoreboard_font_size INTEGER CHECK (scoreboard_font_size > 0),
  timer_font_color TEXT,
  timer_font_size INTEGER CHECK (timer_font_size > 0),
  marquee_text TEXT,
  marquee_color TEXT,
  marquee_speed INTEGER CHECK (marquee_speed >= 0),
  marquee_effect TEXT,
  institutional_bar_color TEXT,
  institutional_bar_transparent INTEGER NOT NULL DEFAULT 0 CHECK (institutional_bar_transparent IN (0, 1)),
  FOREIGN KEY (event_id) REFERENCES events(id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS event_runtime_state (
  id INTEGER PRIMARY KEY,
  event_id INTEGER NOT NULL UNIQUE,
  score_a INTEGER NOT NULL DEFAULT 0 CHECK (score_a >= 0),
  score_b INTEGER NOT NULL DEFAULT 0 CHECK (score_b >= 0),
  period TEXT,
  timer_seconds INTEGER NOT NULL DEFAULT 0 CHECK (timer_seconds >= 0),
  extra_time INTEGER NOT NULL DEFAULT 0 CHECK (extra_time >= 0),
  timer_running INTEGER NOT NULL DEFAULT 0 CHECK (timer_running IN (0, 1)),
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (event_id) REFERENCES events(id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS sync_queue (
  id INTEGER PRIMARY KEY,
  event_id INTEGER NOT NULL,
  payload_json TEXT NOT NULL,
  synced INTEGER NOT NULL DEFAULT 0 CHECK (synced IN (0, 1)),
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (event_id) REFERENCES events(id) ON UPDATE CASCADE ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS audit_logs (
  id INTEGER PRIMARY KEY,
  event_id INTEGER,
  action TEXT NOT NULL,
  metadata_json TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (event_id) REFERENCES events(id) ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_users_role ON users (role);
CREATE INDEX IF NOT EXISTS idx_teams_active ON teams (active);
CREATE INDEX IF NOT EXISTS idx_sponsors_side_active ON sponsors (side, active);
CREATE INDEX IF NOT EXISTS idx_events_status ON events (status);
CREATE INDEX IF NOT EXISTS idx_events_start_datetime ON events (start_datetime);
CREATE INDEX IF NOT EXISTS idx_events_team_a_id ON events (team_a_id);
CREATE INDEX IF NOT EXISTS idx_events_team_b_id ON events (team_b_id);
CREATE INDEX IF NOT EXISTS idx_sync_queue_event_synced_created_at ON sync_queue (event_id, synced, created_at);
CREATE INDEX IF NOT EXISTS idx_audit_logs_event_id_created_at ON audit_logs (event_id, created_at);
