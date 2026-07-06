-- schema.sql — Cigar Lounge Butler Postgres schema
-- Run once against your Railway Postgres instance to create all tables.
--
-- Kept in sync with utils/db.py, which is the source of truth: several
-- tables/columns below are also created at runtime by db.py (CREATE TABLE
-- IF NOT EXISTS / ALTER TABLE ADD COLUMN IF NOT EXISTS), so an existing
-- database self-heals. This file exists so a fresh database can be
-- bootstrapped in one shot.

CREATE TABLE IF NOT EXISTS submissions (
    id                SERIAL PRIMARY KEY,
    submitted_at      TIMESTAMP NOT NULL,
    player_name       TEXT NOT NULL,
    discord_id        TEXT NOT NULL,
    weapon            TEXT,
    subclass          TEXT,
    map               TEXT,
    faction           TEXT,
    takedowns         INTEGER,
    kills             INTEGER,
    deaths            INTEGER,
    vip               BOOLEAN DEFAULT FALSE,
    feats             TEXT,
    message_link      TEXT,
    lobby_rank        INTEGER,
    lobby_size        INTEGER,
    kills_rank        INTEGER,
    team_rank         INTEGER,
    team_size         INTEGER,
    total_lobby_kills INTEGER,
    team_td_ratio     REAL,
    team_kill_share   REAL,
    team_td_share     REAL,
    second_place_td   INTEGER,
    score             BIGINT
);

CREATE TABLE IF NOT EXISTS players (
    discord_id          TEXT PRIMARY KEY,
    player_name         TEXT NOT NULL,
    forum_thread_id     TEXT,
    total_marks         INTEGER DEFAULT 0,
    submission_count    INTEGER DEFAULT 0,
    last_submission     TIMESTAMP,
    weapon_marks        TEXT,
    class_marks         TEXT,
    igns                TEXT[] DEFAULT '{}',
    -- Manual feat-count overrides (NULL = not set, auto-detection applies)
    kills_100_count     INTEGER,
    takedowns_200_count INTEGER,
    triple_count        INTEGER
);

CREATE TABLE IF NOT EXISTS leaderboards (
    id          SERIAL PRIMARY KEY,
    board_name  TEXT NOT NULL,
    thread_id   TEXT,
    message_ids TEXT,
    board_type  TEXT
);

CREATE TABLE IF NOT EXISTS leaderboard_data (
    id           SERIAL PRIMARY KEY,
    board_name   TEXT NOT NULL,
    player_name  TEXT NOT NULL,
    discord_id   TEXT,
    score        INTEGER,
    message_link TEXT,
    weapon       TEXT
);

CREATE TABLE IF NOT EXISTS bounties (
    id                 SERIAL PRIMARY KEY,
    title              TEXT NOT NULL,
    channel_id         TEXT,
    message_id         TEXT,
    theme_emoji        TEXT,
    weapons            TEXT,
    special_challenge  TEXT,
    special_done       BOOLEAN DEFAULT FALSE,
    completions        TEXT,
    active             BOOLEAN DEFAULT TRUE,
    role_id            TEXT,
    forum_channel_id   TEXT,
    completions_msg_id TEXT,
    bonus_msg_id       TEXT,
    progress_msg_id    TEXT,
    start_date         DATE,
    bonus_completions  TEXT DEFAULT '[]'
);

CREATE TABLE IF NOT EXISTS bounty_players (
    id            SERIAL PRIMARY KEY,
    bounty_title  TEXT,
    discord_id    TEXT,
    player_name   TEXT,
    forum_post_id TEXT,
    progress      TEXT
);

CREATE TABLE IF NOT EXISTS registry_cards (
    discord_id      TEXT PRIMARY KEY,
    player_name     TEXT,
    forum_thread_id TEXT
);

CREATE TABLE IF NOT EXISTS special_ops (
    id          SERIAL PRIMARY KEY,
    discord_id  TEXT NOT NULL,
    player_name TEXT,
    achievement TEXT
);

CREATE TABLE IF NOT EXISTS legacy_marks (
    id          SERIAL PRIMARY KEY,
    player_name TEXT,
    weapon      TEXT,
    subclass    TEXT,
    marks       INTEGER
);

CREATE TABLE IF NOT EXISTS legacy_feats (
    id           SERIAL PRIMARY KEY,
    player_name  TEXT,
    emojis       TEXT,
    message_link TEXT
);

CREATE TABLE IF NOT EXISTS legacy_bounties (
    id           SERIAL PRIMARY KEY,
    player_name  TEXT,
    bounty_title TEXT,
    completed    INTEGER
);

CREATE TABLE IF NOT EXISTS challenge_rules (
    id         SERIAL PRIMARY KEY,
    message_id TEXT,
    section    TEXT
);

-- Currently unused by the cogs (add_snapshot/get_snapshots have no callers),
-- but kept matching utils/db.py so the functions work if wired back up.
CREATE TABLE IF NOT EXISTS snapshots (
    id              SERIAL PRIMARY KEY,
    snapshot_date   DATE UNIQUE,
    total_subs      INTEGER,
    weekly_subs     INTEGER,
    active_players  INTEGER,
    top_weapons     TEXT,
    top_maps        TEXT,
    avg_td          REAL,
    avg_kills       REAL,
    highscores_set  INTEGER,
    boards_updated  INTEGER,
    trend_direction TEXT,
    previous_subs   INTEGER
);

CREATE TABLE IF NOT EXISTS hundred_handed (
    id          SERIAL PRIMARY KEY,
    discord_id  TEXT NOT NULL,
    player_name TEXT,
    subclass    TEXT NOT NULL,
    weapon      TEXT NOT NULL,
    achieved_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(discord_id, subclass, weapon)
);

CREATE TABLE IF NOT EXISTS index_posts (
    forum_name TEXT PRIMARY KEY,
    channel_id TEXT,
    message_id TEXT
);

CREATE TABLE IF NOT EXISTS kofi_donations (
    id                  SERIAL PRIMARY KEY,
    kofi_transaction_id TEXT UNIQUE,
    donor_name          TEXT,
    amount              NUMERIC(10,2),
    currency            TEXT,
    received_at         TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS kofi_dashboard (
    id         INT PRIMARY KEY DEFAULT 1,
    channel_id BIGINT,
    message_id BIGINT
);

CREATE TABLE IF NOT EXISTS seasons (
    id         SERIAL PRIMARY KEY,
    label      TEXT,
    started_at TIMESTAMPTZ DEFAULT NOW(),
    ended_at   TIMESTAMPTZ,
    thread_id  TEXT
);

CREATE TABLE IF NOT EXISTS season_bonus (
    id          SERIAL PRIMARY KEY,
    season_id   INT NOT NULL,
    player_name TEXT NOT NULL,
    reason      TEXT NOT NULL,
    points      INT NOT NULL,
    awarded_at  TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(season_id, player_name, reason)
);

CREATE TABLE IF NOT EXISTS season_features (
    season_id INT NOT NULL,
    slot      TEXT NOT NULL,
    value     TEXT,
    PRIMARY KEY (season_id, slot)
);

CREATE TABLE IF NOT EXISTS alltime_records (
    board_name  TEXT NOT NULL,
    player_name TEXT NOT NULL,
    discord_id  TEXT,
    score       INT NOT NULL,
    PRIMARY KEY (board_name, player_name)
);

-- Indexes for common query patterns (mirrors _INDEXES in utils/db.py)
CREATE INDEX IF NOT EXISTS idx_submissions_discord_id ON submissions(discord_id);
CREATE INDEX IF NOT EXISTS idx_submissions_weapon     ON submissions(weapon);
CREATE INDEX IF NOT EXISTS idx_submissions_map        ON submissions(map);
CREATE INDEX IF NOT EXISTS idx_leaderboard_data_board ON leaderboard_data(board_name);
CREATE INDEX IF NOT EXISTS idx_ld_board_discord       ON leaderboard_data(board_name, discord_id);
CREATE INDEX IF NOT EXISTS idx_ld_discord_id          ON leaderboard_data(discord_id);
CREATE INDEX IF NOT EXISTS idx_ld_message_link        ON leaderboard_data(message_link);
CREATE INDEX IF NOT EXISTS idx_bounty_players_title   ON bounty_players(bounty_title);
