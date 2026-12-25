-- Hosted PostgreSQL schema mirror for sieve (matches bsqlite schema in pkg/store).
CREATE TABLE IF NOT EXISTS items (
    id TEXT PRIMARY KEY,
    source_name TEXT NOT NULL,
    kind TEXT NOT NULL,
    tags_csv TEXT NOT NULL DEFAULT '',
    author_handle TEXT NOT NULL DEFAULT '',
    author_name TEXT NOT NULL DEFAULT '',
    title TEXT NOT NULL DEFAULT '',
    text TEXT NOT NULL DEFAULT '',
    url TEXT NOT NULL DEFAULT '',
    quoted_id TEXT,
    retweeted_id TEXT,
    in_reply_to_id TEXT,
    likes BIGINT NOT NULL DEFAULT 0,
    retweets BIGINT NOT NULL DEFAULT 0,
    quotes BIGINT NOT NULL DEFAULT 0,
    replies BIGINT NOT NULL DEFAULT 0,
    views BIGINT NOT NULL DEFAULT 0,
    created_at_epoch BIGINT NOT NULL DEFAULT 0,
    ingested_at_ns BIGINT NOT NULL DEFAULT 0,
    raw_json TEXT NOT NULL DEFAULT '{}'
);
CREATE INDEX IF NOT EXISTS idx_items_created ON items(created_at_epoch DESC);
CREATE INDEX IF NOT EXISTS idx_items_source ON items(source_name, created_at_epoch DESC);
CREATE INDEX IF NOT EXISTS idx_items_author ON items(author_handle, created_at_epoch DESC);

CREATE TABLE IF NOT EXISTS metric_snapshots (
    id BIGSERIAL PRIMARY KEY,
    item_id TEXT NOT NULL,
    likes BIGINT NOT NULL DEFAULT 0,
    retweets BIGINT NOT NULL DEFAULT 0,
    quotes BIGINT NOT NULL DEFAULT 0,
    replies BIGINT NOT NULL DEFAULT 0,
    views BIGINT NOT NULL DEFAULT 0,
    captured_at_ns BIGINT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_snapshots_item ON metric_snapshots(item_id, captured_at_ns DESC);

CREATE TABLE IF NOT EXISTS entities (
    handle TEXT PRIMARY KEY,
    name TEXT NOT NULL DEFAULT '',
    tags_csv TEXT NOT NULL DEFAULT '',
    entity_type TEXT NOT NULL DEFAULT 'unknown',
    is_native BOOLEAN NOT NULL DEFAULT TRUE,
    is_vip BOOLEAN NOT NULL DEFAULT FALSE,
    is_official BOOLEAN NOT NULL DEFAULT FALSE,
    partner_status TEXT NOT NULL DEFAULT 'none',
    followers BIGINT NOT NULL DEFAULT 0,
    median_views BIGINT NOT NULL DEFAULT 0,
    median_likes BIGINT NOT NULL DEFAULT 0,
    notes TEXT NOT NULL DEFAULT '',
    updated_at_ns BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS edges (
    src_handle TEXT NOT NULL,
    dst_handle TEXT NOT NULL,
    kind TEXT NOT NULL,
    weight INTEGER NOT NULL DEFAULT 1,
    item_id TEXT NOT NULL,
    tags_csv TEXT NOT NULL DEFAULT '',
    created_at_epoch BIGINT NOT NULL DEFAULT 0,
    PRIMARY KEY (src_handle, dst_handle, kind, item_id)
);
CREATE INDEX IF NOT EXISTS idx_edges_created ON edges(created_at_epoch DESC);
CREATE INDEX IF NOT EXISTS idx_edges_dst ON edges(dst_handle, created_at_epoch DESC);

CREATE TABLE IF NOT EXISTS content_items (
    id TEXT PRIMARY KEY,
    page TEXT NOT NULL,
    series TEXT NOT NULL,
    status TEXT NOT NULL,
    title TEXT NOT NULL DEFAULT '',
    body TEXT NOT NULL DEFAULT '',
    published_url TEXT,
    created_at_ns BIGINT NOT NULL,
    updated_at_ns BIGINT NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_content_page ON content_items(page, status, updated_at_ns DESC);

CREATE TABLE IF NOT EXISTS content_links (
    content_id TEXT NOT NULL,
    link_kind TEXT NOT NULL,
    target_id TEXT NOT NULL,
    PRIMARY KEY (content_id, link_kind, target_id)
);

CREATE TABLE IF NOT EXISTS source_runs (
    id BIGSERIAL PRIMARY KEY,
    source_name TEXT NOT NULL,
    started_at_ns BIGINT NOT NULL,
    finished_at_ns BIGINT NOT NULL,
    ok BOOLEAN NOT NULL,
    items_added BIGINT NOT NULL DEFAULT 0,
    error_message TEXT NOT NULL DEFAULT ''
);
CREATE INDEX IF NOT EXISTS idx_source_runs_name ON source_runs(source_name, finished_at_ns DESC);
