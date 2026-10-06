-- Survivor League — schema for MySQL
-- Run this file when you need to create or update the database.
-- Drops all tables then recreates them and inserts NFL teams.
-- users: login only; nullable password_hash and email_verified for "may sign up later".
-- user_details: everything else (profile, league, display name, contact, opt-ins).
-- entries: one row per pool entry number (1-4 per user); picks and standings are per entry.

-- ---------------------------------------------------------------------------
-- Drop tables (child tables first; FK checks disabled so order does not matter)
-- ---------------------------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS picks, entries, week_teams, games, user_details, league_settings, weeks, teams, leagues, users;
SET FOREIGN_KEY_CHECKS = 1;

-- ---------------------------------------------------------------------------
-- Leagues (must exist before user_details, league_settings, weeks)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS leagues (
  id         CHAR(36)     NOT NULL PRIMARY KEY,
  name       VARCHAR(255) NOT NULL,
  sport      VARCHAR(64)  NOT NULL DEFAULT 'nfl',
  start_date DATE         NULL,
  end_date   DATE         NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- League settings (rules, lock time, visibility, etc.)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS league_settings (
  league_id                      CHAR(36)   NOT NULL PRIMARY KEY,
  allow_same_team_multiple_times TINYINT(1) NOT NULL DEFAULT 0,
  lock_time_default              TIME       NULL COMMENT 'default time of day picks close (e.g. 13:00)',
  stats_visible                  TINYINT(1) NOT NULL DEFAULT 1,
  created_at                     DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at                     DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_ls_league FOREIGN KEY (league_id) REFERENCES leagues(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Users (login only). password_hash NULL = no account yet (may sign up later).
-- Only allow login when password_hash IS NOT NULL (and optionally email_verified).
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id             CHAR(36)     NOT NULL PRIMARY KEY,
  email          VARCHAR(255) NULL UNIQUE COMMENT 'nullable for placeholder; set when they sign up',
  password_hash  VARCHAR(255) NULL COMMENT 'NULL = cannot log in yet; set when they sign up',
  email_verified TINYINT(1)   NOT NULL DEFAULT 0,
  created_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- User details (everything not needed for sign-in). One row per user per league.
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS user_details (
  id            CHAR(36)     NOT NULL PRIMARY KEY,
  user_id       CHAR(36)     NOT NULL,
  league_id     CHAR(36)     NULL,
  display_name  VARCHAR(255) NULL,
  phone         VARCHAR(50)  NULL,
  avatar        VARCHAR(512) NULL COMMENT 'URL or path to avatar',
  email_opt_in  TINYINT(1)   NOT NULL DEFAULT 1,
  sms_opt_in    TINYINT(1)   NOT NULL DEFAULT 0,
  role          ENUM('admin', 'member') NOT NULL DEFAULT 'member',
  profile_set   TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '1 = user dismissed welcome prompt',
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_user_league (user_id, league_id),
  CONSTRAINT fk_ud_user   FOREIGN KEY (user_id)  REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_ud_league FOREIGN KEY (league_id) REFERENCES leagues(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Weeks (per league)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS weeks (
  id         CHAR(36)   NOT NULL PRIMARY KEY,
  league_id  CHAR(36)   NOT NULL,
  label      VARCHAR(64) NOT NULL COMMENT 'e.g. Week 1',
  sequence   INT        NOT NULL,
  lock_at    DATETIME   NULL COMMENT 'picks close at this time',
  created_at DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_league_sequence (league_id, sequence),
  CONSTRAINT fk_w_league FOREIGN KEY (league_id) REFERENCES leagues(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Teams (master list, e.g. NFL)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS teams (
  id               CHAR(36)     NOT NULL PRIMARY KEY,
  name             VARCHAR(255) NOT NULL,
  abbreviation     VARCHAR(16)  NULL,
  sport            VARCHAR(64)  NOT NULL DEFAULT 'nfl',
  bye_week         TINYINT UNSIGNED NULL COMMENT 'NFL regular-season bye week (1-18)',
  primary_color    CHAR(7)      NULL COMMENT 'hex, e.g. #FB4F14',
  secondary_color  CHAR(7)      NULL,
  conference       VARCHAR(8)   NULL COMMENT 'AFC or NFC',
  division         VARCHAR(16)  NULL COMMENT 'e.g. West',
  espn_team_id     VARCHAR(16)  NULL COMMENT 'optional external id for score sync',
  created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------------
-- Games (NFL schedule + results; seeded per season)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS games (
  id           CHAR(36)     NOT NULL PRIMARY KEY,
  season       SMALLINT     NOT NULL,
  week         TINYINT UNSIGNED NOT NULL,
  away_team    VARCHAR(255) NOT NULL,
  home_team    VARCHAR(255) NOT NULL,
  kickoff_at   DATETIME     NULL COMMENT 'scheduled game start (local-style timestamp; refine later)',
  away_score   SMALLINT UNSIGNED NULL,
  home_score   SMALLINT UNSIGNED NULL,
  winner       VARCHAR(255) NULL COMMENT 'team name; NULL until final',
  is_tie       TINYINT(1)   NOT NULL DEFAULT 0,
  status       ENUM('scheduled','in_progress','final','postponed','canceled') NOT NULL DEFAULT 'scheduled',
  external_id  VARCHAR(64)  NULL COMMENT 'e.g. ESPN event id for score sync',
  synced_at    DATETIME     NULL,
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_season_week_matchup (season, week, away_team, home_team),
  KEY idx_season_week (season, week)
);


-- ---------------------------------------------------------------------------
-- Teams playing in a given week (which teams can be picked)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS week_teams (
  week_id    CHAR(36) NOT NULL,
  team_id    CHAR(36) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (week_id, team_id),
  CONSTRAINT fk_wt_week FOREIGN KEY (week_id) REFERENCES weeks(id) ON DELETE CASCADE,
  CONSTRAINT fk_wt_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Entries (one row per pool number; a user may have 1-4 entries in a league)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS entries (
  id            CHAR(36)     NOT NULL PRIMARY KEY,
  league_id     CHAR(36)     NOT NULL,
  entry_number  INT          NOT NULL COMMENT 'pool number used in email picks (e.g. 100, 101)',
  user_id       CHAR(36)     NOT NULL,
  status        ENUM('active', 'eliminated') NOT NULL DEFAULT 'active',
  paid          TINYINT(1)   NOT NULL DEFAULT 0,
  created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_league_entry_number (league_id, entry_number),
  KEY idx_league_user (league_id, user_id),
  CONSTRAINT fk_e_league FOREIGN KEY (league_id) REFERENCES leagues(id) ON DELETE CASCADE,
  CONSTRAINT fk_e_user   FOREIGN KEY (user_id)   REFERENCES users(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- Picks (one per entry per league per week)
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS picks (
  id         CHAR(36) NOT NULL PRIMARY KEY,
  league_id  CHAR(36) NOT NULL,
  week_id    CHAR(36) NOT NULL,
  entry_id   CHAR(36) NOT NULL,
  team_id    CHAR(36) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_league_week_entry (league_id, week_id, entry_id),
  CONSTRAINT fk_p_league FOREIGN KEY (league_id) REFERENCES leagues(id) ON DELETE CASCADE,
  CONSTRAINT fk_p_week   FOREIGN KEY (week_id)   REFERENCES weeks(id) ON DELETE CASCADE,
  CONSTRAINT fk_p_entry  FOREIGN KEY (entry_id)  REFERENCES entries(id) ON DELETE CASCADE,
  CONSTRAINT fk_p_team   FOREIGN KEY (team_id)   REFERENCES teams(id) ON DELETE CASCADE
);

-- ---------------------------------------------------------------------------
-- NFL teams (all 32) — 2026 bye weeks
-- ---------------------------------------------------------------------------
INSERT INTO teams (id, name, abbreviation, sport, bye_week, primary_color, secondary_color, conference, division) VALUES
(UUID(), 'Arizona Cardinals', 'ARI', 'nfl', 14, '#97233F', '#000000', 'NFC', 'West'),
(UUID(), 'Atlanta Falcons', 'ATL', 'nfl', 11, '#A71930', '#000000', 'NFC', 'South'),
(UUID(), 'Baltimore Ravens', 'BAL', 'nfl', 13, '#241773', '#000000', 'AFC', 'North'),
(UUID(), 'Buffalo Bills', 'BUF', 'nfl', 7, '#00338D', '#C60C30', 'AFC', 'East'),
(UUID(), 'Carolina Panthers', 'CAR', 'nfl', 5, '#0085CA', '#101820', 'NFC', 'South'),
(UUID(), 'Chicago Bears', 'CHI', 'nfl', 10, '#0B162A', '#C83803', 'NFC', 'North'),
(UUID(), 'Cincinnati Bengals', 'CIN', 'nfl', 6, '#FB4F14', '#000000', 'AFC', 'North'),
(UUID(), 'Cleveland Browns', 'CLE', 'nfl', 11, '#311D00', '#FF3C00', 'AFC', 'North'),
(UUID(), 'Dallas Cowboys', 'DAL', 'nfl', 14, '#003594', '#869397', 'NFC', 'East'),
(UUID(), 'Denver Broncos', 'DEN', 'nfl', 10, '#FB4F14', '#002244', 'AFC', 'West'),
(UUID(), 'Detroit Lions', 'DET', 'nfl', 6, '#0076B6', '#B0B7BC', 'NFC', 'North'),
(UUID(), 'Green Bay Packers', 'GB', 'nfl', 11, '#203731', '#FFB612', 'NFC', 'North'),
(UUID(), 'Houston Texans', 'HOU', 'nfl', 8, '#03202F', '#A71930', 'AFC', 'South'),
(UUID(), 'Indianapolis Colts', 'IND', 'nfl', 13, '#002C5F', '#A2AAAD', 'AFC', 'South'),
(UUID(), 'Jacksonville Jaguars', 'JAX', 'nfl', 7, '#101820', '#D7A22A', 'AFC', 'South'),
(UUID(), 'Kansas City Chiefs', 'KC', 'nfl', 5, '#E31837', '#FFB612', 'AFC', 'West'),
(UUID(), 'Las Vegas Raiders', 'LV', 'nfl', 13, '#000000', '#A5ACAF', 'AFC', 'West'),
(UUID(), 'Los Angeles Chargers', 'LAC', 'nfl', 7, '#0080C6', '#FFC20E', 'AFC', 'West'),
(UUID(), 'Los Angeles Rams', 'LAR', 'nfl', 11, '#003594', '#FFA300', 'NFC', 'West'),
(UUID(), 'Miami Dolphins', 'MIA', 'nfl', 6, '#008E97', '#FC4C02', 'AFC', 'East'),
(UUID(), 'Minnesota Vikings', 'MIN', 'nfl', 6, '#4F2683', '#FFC62F', 'NFC', 'North'),
(UUID(), 'New England Patriots', 'NE', 'nfl', 11, '#002244', '#C60C30', 'AFC', 'East'),
(UUID(), 'New Orleans Saints', 'NO', 'nfl', 8, '#D3BC8D', '#101820', 'NFC', 'South'),
(UUID(), 'New York Giants', 'NYG', 'nfl', 8, '#0B2265', '#A71930', 'NFC', 'East'),
(UUID(), 'New York Jets', 'NYJ', 'nfl', 13, '#125740', '#000000', 'AFC', 'East'),
(UUID(), 'Philadelphia Eagles', 'PHI', 'nfl', 10, '#004C54', '#A5ACAF', 'NFC', 'East'),
(UUID(), 'Pittsburgh Steelers', 'PIT', 'nfl', 9, '#FFB612', '#101820', 'AFC', 'North'),
(UUID(), 'San Francisco 49ers', 'SF', 'nfl', 8, '#AA0000', '#B3995D', 'NFC', 'West'),
(UUID(), 'Seattle Seahawks', 'SEA', 'nfl', 11, '#002244', '#69BE28', 'NFC', 'West'),
(UUID(), 'Tampa Bay Buccaneers', 'TB', 'nfl', 10, '#D50A0A', '#FF7900', 'NFC', 'South'),
(UUID(), 'Tennessee Titans', 'TEN', 'nfl', 9, '#0C2340', '#4B92DB', 'AFC', 'South'),
(UUID(), 'Washington Commanders', 'WAS', 'nfl', 7, '#5A1414', '#FFB612', 'NFC', 'East');


-- ---------------------------------------------------------------------------
-- NFL games (2026 regular season, 272 games)
-- ---------------------------------------------------------------------------
INSERT INTO games (id, season, week, away_team, home_team, kickoff_at, status) VALUES
(UUID(), 2026, 1, 'New England Patriots', 'Seattle Seahawks', '2026-09-09 20:20:00', 'scheduled'),
(UUID(), 2026, 1, 'San Francisco 49ers', 'Los Angeles Rams', '2026-09-10 20:15:00', 'scheduled'),
(UUID(), 2026, 1, 'Chicago Bears', 'Carolina Panthers', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Tampa Bay Buccaneers', 'Cincinnati Bengals', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'New Orleans Saints', 'Detroit Lions', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Buffalo Bills', 'Houston Texans', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Baltimore Ravens', 'Indianapolis Colts', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Cleveland Browns', 'Jacksonville Jaguars', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Atlanta Falcons', 'Pittsburgh Steelers', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'New York Jets', 'Tennessee Titans', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Arizona Cardinals', 'Los Angeles Chargers', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Miami Dolphins', 'Las Vegas Raiders', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Green Bay Packers', 'Minnesota Vikings', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Washington Commanders', 'Philadelphia Eagles', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Dallas Cowboys', 'New York Giants', '2026-09-13 13:00:00', 'scheduled'),
(UUID(), 2026, 1, 'Denver Broncos', 'Kansas City Chiefs', '2026-09-14 20:15:00', 'scheduled'),
(UUID(), 2026, 2, 'Detroit Lions', 'Buffalo Bills', '2026-09-17 20:15:00', 'scheduled'),
(UUID(), 2026, 2, 'Carolina Panthers', 'Atlanta Falcons', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'New Orleans Saints', 'Baltimore Ravens', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Minnesota Vikings', 'Chicago Bears', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Cincinnati Bengals', 'Houston Texans', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Pittsburgh Steelers', 'New England Patriots', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Green Bay Packers', 'New York Jets', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Cleveland Browns', 'Tampa Bay Buccaneers', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Philadelphia Eagles', 'Tennessee Titans', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Jacksonville Jaguars', 'Denver Broncos', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Las Vegas Raiders', 'Los Angeles Chargers', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Seattle Seahawks', 'Arizona Cardinals', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Washington Commanders', 'Dallas Cowboys', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Miami Dolphins', 'San Francisco 49ers', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'Indianapolis Colts', 'Kansas City Chiefs', '2026-09-20 13:00:00', 'scheduled'),
(UUID(), 2026, 2, 'New York Giants', 'Los Angeles Rams', '2026-09-21 20:15:00', 'scheduled'),
(UUID(), 2026, 3, 'Atlanta Falcons', 'Green Bay Packers', '2026-09-24 20:15:00', 'scheduled'),
(UUID(), 2026, 3, 'Los Angeles Chargers', 'Buffalo Bills', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Carolina Panthers', 'Cleveland Browns', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'New York Jets', 'Detroit Lions', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Houston Texans', 'Indianapolis Colts', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'New England Patriots', 'Jacksonville Jaguars', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Kansas City Chiefs', 'Miami Dolphins', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Tennessee Titans', 'New York Giants', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Cincinnati Bengals', 'Pittsburgh Steelers', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Seattle Seahawks', 'Washington Commanders', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Arizona Cardinals', 'San Francisco 49ers', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Minnesota Vikings', 'Tampa Bay Buccaneers', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Baltimore Ravens', 'Dallas Cowboys', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Las Vegas Raiders', 'New Orleans Saints', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Los Angeles Rams', 'Denver Broncos', '2026-09-27 13:00:00', 'scheduled'),
(UUID(), 2026, 3, 'Philadelphia Eagles', 'Chicago Bears', '2026-09-28 20:15:00', 'scheduled'),
(UUID(), 2026, 4, 'Pittsburgh Steelers', 'Cleveland Browns', '2026-10-01 20:15:00', 'scheduled'),
(UUID(), 2026, 4, 'Indianapolis Colts', 'Washington Commanders', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Tennessee Titans', 'Baltimore Ravens', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'New England Patriots', 'Buffalo Bills', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'New York Jets', 'Chicago Bears', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Jacksonville Jaguars', 'Cincinnati Bengals', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Dallas Cowboys', 'Houston Texans', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Arizona Cardinals', 'New York Giants', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Los Angeles Rams', 'Philadelphia Eagles', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Green Bay Packers', 'Tampa Bay Buccaneers', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Miami Dolphins', 'Minnesota Vikings', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Kansas City Chiefs', 'Las Vegas Raiders', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Los Angeles Chargers', 'Seattle Seahawks', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Denver Broncos', 'San Francisco 49ers', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Detroit Lions', 'Carolina Panthers', '2026-10-04 13:00:00', 'scheduled'),
(UUID(), 2026, 4, 'Atlanta Falcons', 'New Orleans Saints', '2026-10-05 20:15:00', 'scheduled'),
(UUID(), 2026, 5, 'Tampa Bay Buccaneers', 'Dallas Cowboys', '2026-10-08 20:15:00', 'scheduled'),
(UUID(), 2026, 5, 'Philadelphia Eagles', 'Jacksonville Jaguars', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Cincinnati Bengals', 'Miami Dolphins', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Las Vegas Raiders', 'New England Patriots', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Minnesota Vikings', 'New Orleans Saints', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Cleveland Browns', 'New York Jets', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Indianapolis Colts', 'Pittsburgh Steelers', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Houston Texans', 'Tennessee Titans', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'New York Giants', 'Washington Commanders', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Denver Broncos', 'Los Angeles Chargers', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Detroit Lions', 'Arizona Cardinals', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Chicago Bears', 'Green Bay Packers', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'San Francisco 49ers', 'Seattle Seahawks', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Baltimore Ravens', 'Atlanta Falcons', '2026-10-11 13:00:00', 'scheduled'),
(UUID(), 2026, 5, 'Buffalo Bills', 'Los Angeles Rams', '2026-10-12 20:15:00', 'scheduled'),
(UUID(), 2026, 6, 'Seattle Seahawks', 'Denver Broncos', '2026-10-15 20:15:00', 'scheduled'),
(UUID(), 2026, 6, 'Houston Texans', 'Jacksonville Jaguars', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Chicago Bears', 'Atlanta Falcons', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Baltimore Ravens', 'Cleveland Browns', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Tennessee Titans', 'Indianapolis Colts', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'New York Jets', 'New England Patriots', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'New Orleans Saints', 'New York Giants', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Carolina Panthers', 'Philadelphia Eagles', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Pittsburgh Steelers', 'Tampa Bay Buccaneers', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Arizona Cardinals', 'Los Angeles Rams', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Los Angeles Chargers', 'Kansas City Chiefs', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Buffalo Bills', 'Las Vegas Raiders', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Dallas Cowboys', 'Green Bay Packers', '2026-10-18 13:00:00', 'scheduled'),
(UUID(), 2026, 6, 'Washington Commanders', 'San Francisco 49ers', '2026-10-19 20:15:00', 'scheduled'),
(UUID(), 2026, 7, 'New England Patriots', 'Chicago Bears', '2026-10-22 20:15:00', 'scheduled'),
(UUID(), 2026, 7, 'Pittsburgh Steelers', 'New Orleans Saints', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'San Francisco 49ers', 'Atlanta Falcons', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Cincinnati Bengals', 'Baltimore Ravens', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Tampa Bay Buccaneers', 'Carolina Panthers', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'New York Giants', 'Houston Texans', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Indianapolis Colts', 'Minnesota Vikings', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Miami Dolphins', 'New York Jets', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Cleveland Browns', 'Tennessee Titans', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Denver Broncos', 'Arizona Cardinals', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Green Bay Packers', 'Detroit Lions', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Los Angeles Rams', 'Las Vegas Raiders', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Kansas City Chiefs', 'Seattle Seahawks', '2026-10-25 13:00:00', 'scheduled'),
(UUID(), 2026, 7, 'Dallas Cowboys', 'Philadelphia Eagles', '2026-10-26 20:15:00', 'scheduled'),
(UUID(), 2026, 8, 'Carolina Panthers', 'Green Bay Packers', '2026-10-29 20:15:00', 'scheduled'),
(UUID(), 2026, 8, 'Baltimore Ravens', 'Buffalo Bills', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Tennessee Titans', 'Cincinnati Bengals', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Arizona Cardinals', 'Dallas Cowboys', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Minnesota Vikings', 'Detroit Lions', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Indianapolis Colts', 'Jacksonville Jaguars', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Las Vegas Raiders', 'New York Jets', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Cleveland Browns', 'Pittsburgh Steelers', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Atlanta Falcons', 'Tampa Bay Buccaneers', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Los Angeles Chargers', 'Los Angeles Rams', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Kansas City Chiefs', 'Denver Broncos', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'New England Patriots', 'Miami Dolphins', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Philadelphia Eagles', 'Washington Commanders', '2026-11-01 13:00:00', 'scheduled'),
(UUID(), 2026, 8, 'Chicago Bears', 'Seattle Seahawks', '2026-11-02 20:15:00', 'scheduled'),
(UUID(), 2026, 9, 'Jacksonville Jaguars', 'Baltimore Ravens', '2026-11-05 20:15:00', 'scheduled'),
(UUID(), 2026, 9, 'Cincinnati Bengals', 'Atlanta Falcons', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Denver Broncos', 'Carolina Panthers', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Dallas Cowboys', 'Indianapolis Colts', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'New York Jets', 'Kansas City Chiefs', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Detroit Lions', 'Miami Dolphins', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Cleveland Browns', 'New Orleans Saints', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'New York Giants', 'Philadelphia Eagles', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Los Angeles Rams', 'Washington Commanders', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Houston Texans', 'Los Angeles Chargers', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Las Vegas Raiders', 'San Francisco 49ers', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Green Bay Packers', 'New England Patriots', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Arizona Cardinals', 'Seattle Seahawks', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Tampa Bay Buccaneers', 'Chicago Bears', '2026-11-08 13:00:00', 'scheduled'),
(UUID(), 2026, 9, 'Buffalo Bills', 'Minnesota Vikings', '2026-11-09 20:15:00', 'scheduled'),
(UUID(), 2026, 10, 'Washington Commanders', 'New York Giants', '2026-11-12 20:15:00', 'scheduled'),
(UUID(), 2026, 10, 'New England Patriots', 'Detroit Lions', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Kansas City Chiefs', 'Atlanta Falcons', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Houston Texans', 'Cleveland Browns', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Minnesota Vikings', 'Green Bay Packers', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Miami Dolphins', 'Indianapolis Colts', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Carolina Panthers', 'New Orleans Saints', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Buffalo Bills', 'New York Jets', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Jacksonville Jaguars', 'Tennessee Titans', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Los Angeles Rams', 'Arizona Cardinals', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Seattle Seahawks', 'Las Vegas Raiders', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'San Francisco 49ers', 'Dallas Cowboys', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Pittsburgh Steelers', 'Cincinnati Bengals', '2026-11-15 13:00:00', 'scheduled'),
(UUID(), 2026, 10, 'Los Angeles Chargers', 'Baltimore Ravens', '2026-11-16 20:15:00', 'scheduled'),
(UUID(), 2026, 11, 'Indianapolis Colts', 'Houston Texans', '2026-11-19 20:15:00', 'scheduled'),
(UUID(), 2026, 11, 'Miami Dolphins', 'Buffalo Bills', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Baltimore Ravens', 'Carolina Panthers', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'New Orleans Saints', 'Chicago Bears', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Tennessee Titans', 'Dallas Cowboys', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Tampa Bay Buccaneers', 'Detroit Lions', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Arizona Cardinals', 'Kansas City Chiefs', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Jacksonville Jaguars', 'New York Giants', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'New York Jets', 'Los Angeles Chargers', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Las Vegas Raiders', 'Denver Broncos', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Pittsburgh Steelers', 'Philadelphia Eagles', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Minnesota Vikings', 'San Francisco 49ers', '2026-11-22 13:00:00', 'scheduled'),
(UUID(), 2026, 11, 'Cincinnati Bengals', 'Washington Commanders', '2026-11-23 20:15:00', 'scheduled'),
(UUID(), 2026, 12, 'Green Bay Packers', 'Los Angeles Rams', '2026-11-25 20:20:00', 'scheduled'),
(UUID(), 2026, 12, 'Chicago Bears', 'Detroit Lions', '2026-11-26 20:15:00', 'scheduled'),
(UUID(), 2026, 12, 'Philadelphia Eagles', 'Dallas Cowboys', '2026-11-26 20:15:00', 'scheduled'),
(UUID(), 2026, 12, 'Kansas City Chiefs', 'Buffalo Bills', '2026-11-26 20:15:00', 'scheduled'),
(UUID(), 2026, 12, 'Denver Broncos', 'Pittsburgh Steelers', '2026-11-27 15:00:00', 'scheduled'),
(UUID(), 2026, 12, 'New Orleans Saints', 'Cincinnati Bengals', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Las Vegas Raiders', 'Cleveland Browns', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Baltimore Ravens', 'Houston Texans', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'New York Giants', 'Indianapolis Colts', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'New York Jets', 'Miami Dolphins', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Atlanta Falcons', 'Minnesota Vikings', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Tennessee Titans', 'Jacksonville Jaguars', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Washington Commanders', 'Arizona Cardinals', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Seattle Seahawks', 'San Francisco 49ers', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'New England Patriots', 'Los Angeles Chargers', '2026-11-29 13:00:00', 'scheduled'),
(UUID(), 2026, 12, 'Carolina Panthers', 'Tampa Bay Buccaneers', '2026-11-30 20:15:00', 'scheduled'),
(UUID(), 2026, 13, 'Kansas City Chiefs', 'Los Angeles Rams', '2026-12-03 20:15:00', 'scheduled'),
(UUID(), 2026, 13, 'Detroit Lions', 'Atlanta Falcons', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Jacksonville Jaguars', 'Chicago Bears', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Cincinnati Bengals', 'Cleveland Browns', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Green Bay Packers', 'New Orleans Saints', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'San Francisco 49ers', 'New York Giants', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Los Angeles Chargers', 'Tampa Bay Buccaneers', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Washington Commanders', 'Tennessee Titans', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Philadelphia Eagles', 'Arizona Cardinals', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Miami Dolphins', 'Denver Broncos', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Carolina Panthers', 'Minnesota Vikings', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Buffalo Bills', 'New England Patriots', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Houston Texans', 'Pittsburgh Steelers', '2026-12-06 13:00:00', 'scheduled'),
(UUID(), 2026, 13, 'Dallas Cowboys', 'Seattle Seahawks', '2026-12-07 20:15:00', 'scheduled'),
(UUID(), 2026, 14, 'Minnesota Vikings', 'New England Patriots', '2026-12-10 20:15:00', 'scheduled'),
(UUID(), 2026, 14, 'Tampa Bay Buccaneers', 'Baltimore Ravens', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'New Orleans Saints', 'Carolina Panthers', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Atlanta Falcons', 'Cleveland Browns', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Tennessee Titans', 'Detroit Lions', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Chicago Bears', 'Miami Dolphins', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Denver Broncos', 'New York Jets', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Indianapolis Colts', 'Philadelphia Eagles', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Houston Texans', 'Washington Commanders', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Los Angeles Chargers', 'Las Vegas Raiders', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Kansas City Chiefs', 'Cincinnati Bengals', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'New York Giants', 'Seattle Seahawks', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Los Angeles Rams', 'San Francisco 49ers', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Buffalo Bills', 'Green Bay Packers', '2026-12-13 13:00:00', 'scheduled'),
(UUID(), 2026, 14, 'Pittsburgh Steelers', 'Jacksonville Jaguars', '2026-12-14 20:15:00', 'scheduled'),
(UUID(), 2026, 15, 'San Francisco 49ers', 'Los Angeles Chargers', '2026-12-17 20:15:00', 'scheduled'),
(UUID(), 2026, 15, 'Seattle Seahawks', 'Philadelphia Eagles', '2026-12-19 16:30:00', 'scheduled'),
(UUID(), 2026, 15, 'Chicago Bears', 'Buffalo Bills', '2026-12-19 16:30:00', 'scheduled'),
(UUID(), 2026, 15, 'Cincinnati Bengals', 'Carolina Panthers', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Miami Dolphins', 'Green Bay Packers', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Jacksonville Jaguars', 'Houston Texans', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Cleveland Browns', 'New York Giants', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Baltimore Ravens', 'Pittsburgh Steelers', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'New Orleans Saints', 'Tampa Bay Buccaneers', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Indianapolis Colts', 'Tennessee Titans', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Atlanta Falcons', 'Washington Commanders', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'New York Jets', 'Arizona Cardinals', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Dallas Cowboys', 'Los Angeles Rams', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Denver Broncos', 'Las Vegas Raiders', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'Detroit Lions', 'Minnesota Vikings', '2026-12-20 13:00:00', 'scheduled'),
(UUID(), 2026, 15, 'New England Patriots', 'Kansas City Chiefs', '2026-12-21 20:15:00', 'scheduled'),
(UUID(), 2026, 16, 'Houston Texans', 'Philadelphia Eagles', '2026-12-24 20:15:00', 'scheduled'),
(UUID(), 2026, 16, 'Green Bay Packers', 'Chicago Bears', '2026-12-25 15:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Buffalo Bills', 'Denver Broncos', '2026-12-25 15:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Los Angeles Rams', 'Seattle Seahawks', '2026-12-25 15:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Tampa Bay Buccaneers', 'Atlanta Falcons', NULL, 'scheduled'),
(UUID(), 2026, 16, 'Cincinnati Bengals', 'Indianapolis Colts', NULL, 'scheduled'),
(UUID(), 2026, 16, 'Washington Commanders', 'Minnesota Vikings', NULL, 'scheduled'),
(UUID(), 2026, 16, 'Carolina Panthers', 'Pittsburgh Steelers', NULL, 'scheduled'),
(UUID(), 2026, 16, 'Cleveland Browns', 'Baltimore Ravens', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Los Angeles Chargers', 'Miami Dolphins', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Arizona Cardinals', 'New Orleans Saints', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'New England Patriots', 'New York Jets', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Tennessee Titans', 'Las Vegas Raiders', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'San Francisco 49ers', 'Kansas City Chiefs', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'Jacksonville Jaguars', 'Dallas Cowboys', '2026-12-27 13:00:00', 'scheduled'),
(UUID(), 2026, 16, 'New York Giants', 'Detroit Lions', '2026-12-28 20:15:00', 'scheduled'),
(UUID(), 2026, 17, 'Baltimore Ravens', 'Cincinnati Bengals', '2026-12-31 20:15:00', 'scheduled'),
(UUID(), 2026, 17, 'Washington Commanders', 'Jacksonville Jaguars', NULL, 'scheduled'),
(UUID(), 2026, 17, 'Kansas City Chiefs', 'Los Angeles Chargers', NULL, 'scheduled'),
(UUID(), 2026, 17, 'Denver Broncos', 'New England Patriots', NULL, 'scheduled'),
(UUID(), 2026, 17, 'Los Angeles Rams', 'Tampa Bay Buccaneers', NULL, 'scheduled'),
(UUID(), 2026, 17, 'New Orleans Saints', 'Atlanta Falcons', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Seattle Seahawks', 'Carolina Panthers', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Indianapolis Colts', 'Cleveland Browns', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'New York Giants', 'Dallas Cowboys', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Buffalo Bills', 'Miami Dolphins', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Minnesota Vikings', 'New York Jets', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Pittsburgh Steelers', 'Tennessee Titans', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Las Vegas Raiders', 'Arizona Cardinals', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Detroit Lions', 'Chicago Bears', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Philadelphia Eagles', 'San Francisco 49ers', '2027-01-03 13:00:00', 'scheduled'),
(UUID(), 2026, 17, 'Houston Texans', 'Green Bay Packers', '2027-01-04 20:15:00', 'scheduled'),
(UUID(), 2026, 18, 'San Francisco 49ers', 'Arizona Cardinals', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Pittsburgh Steelers', 'Baltimore Ravens', NULL, 'scheduled'),
(UUID(), 2026, 18, 'New York Jets', 'Buffalo Bills', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Atlanta Falcons', 'Carolina Panthers', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Cleveland Browns', 'Cincinnati Bengals', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Los Angeles Chargers', 'Denver Broncos', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Detroit Lions', 'Green Bay Packers', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Tennessee Titans', 'Houston Texans', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Jacksonville Jaguars', 'Indianapolis Colts', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Las Vegas Raiders', 'Kansas City Chiefs', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Seattle Seahawks', 'Los Angeles Rams', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Chicago Bears', 'Minnesota Vikings', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Miami Dolphins', 'New England Patriots', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Tampa Bay Buccaneers', 'New Orleans Saints', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Philadelphia Eagles', 'New York Giants', NULL, 'scheduled'),
(UUID(), 2026, 18, 'Dallas Cowboys', 'Washington Commanders', NULL, 'scheduled');


-- ---------------------------------------------------------------------------
-- Default league
-- ---------------------------------------------------------------------------
SET @league_id = '00000000-0000-0000-0000-000000000001';

INSERT INTO leagues (id, name, sport, start_date, end_date) VALUES
(@league_id, 'BMD Survivor Pool', 'nfl', '2026-09-09', '2027-01-04');

INSERT INTO league_settings (league_id) VALUES (@league_id);

-- ---------------------------------------------------------------------------
-- Dev test user (skip registration after re-running schema)
-- Login: kyzereye@gmail.com / yourpassword
-- ---------------------------------------------------------------------------
SET @dev_user_id = '11111111-2222-3333-4444-555555555555';

INSERT INTO users (id, email, password_hash, email_verified) VALUES
(
  @dev_user_id,
  'kyzereye@gmail.com',
  '$2b$10$bdyH1IEsJcFg0BTWuJ02GOhLnp6ksE1fuxBNIyuBrTJqkmNgJkB0K',
  1
);

INSERT INTO user_details (id, user_id, league_id, display_name, phone, email_opt_in, sms_opt_in, role) VALUES
(
  'aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee',
  @dev_user_id,
  @league_id,
  'Jeff',
  '5551234567',
  1,
  0,
  'admin'
);

