# sieve

Config-driven media intelligence, attention-graph, trend detection, and editorial ledger CLI + MCP server.

All sources, schedules, editorial pages, lint rules, and Lua hooks live outside the codebase in TOML and script files (default `~/.config/sieve/`).

## Features

- **Pluggable ingestion:** X lists, users, searches, and articles (via `leech`), RSS 2.0 / Atom feeds, CSV / Google Sheets (row-per-entity and multi-column partner/blacklist matrices), and local Git repositories.
- **Queryable history store:** SQLite WAL + FTS5 + JSON1 (`~/.local/share/sieve/sieve.db`) with read-only `SELECT` / allowlisted `PRAGMA` SQL queries and a PostgreSQL schema mirror in `migrations/postgres.sql`.
- **Attention graph and trends:** Seeded authority ranking, 1-hop and 2-hop VIP discovery, Tarjan SCC debate detection, story clustering, heavy-hitter and virality quantile scoring.
- **Fail-closed editorial workflow:** Pre-clustered briefs that exclude already-covered items, blacklisted entities, and spotlight cooldowns; regex/slop linter; unified diff checker; full draft/approved/published/rejected content ledger.
- **Scriptable automation:** Per-source cron schedules, sandboxed Lua 5.1 `on_ingest` hooks, and live config hot-reload in daemon mode.
- **CLI + 8-tool MCP server:** Both stdio and Streamable HTTP (`GET /health`, `POST /mcp`) with constant-time Bearer auth for remote hosting.
- **Self-audit:** `sieve doctor` verifies DB counts, FTS5 parity, config uniqueness, external paths, source freshness, `leech` reachability, and cookies presence.

## Install

Prebuilt Linux x86_64 binary (no toolchain required):

```bash
curl -fsSL https://raw.githubusercontent.com/keyurbodar/sieve/main/install.sh | sh
```

Or build from source:

```bash
blood build sieve.app.main -o ./sieve --release
blood test --all-reaching
```

## Quick Start

```bash
# Sync all enabled sources from ~/.config/sieve/sieve.toml
sieve sync

# Audit system health
sieve doctor
```

## CLI Usage

```bash
# Ingestion & SQL
./sieve sync [SOURCE]
./sieve query "<fts_query>" [--limit 20]
./sieve sql "SELECT source_name, COUNT(*) AS n FROM items GROUP BY source_name"

# Intelligence & Telemetry
./sieve graph <TAG> [--window 168]
./sieve trends <TAG> [--window 168]
./sieve perf <PAGE> [--window 720]
./sieve brief <PAGE> <SERIES> [--window 24]

# Editorial ledger & fail-closed lint
./sieve content add --page <PAGE> --series <SERIES> --title "<TITLE>" --body "<BODY>" [--item-ids id1,id2] [--handles h1,h2]
./sieve content approve <ID>
./sieve content publish <ID> --url "<URL>"
./sieve content reject <ID>
./sieve content list [--page <PAGE>] [--status draft|approved|published|rejected]
./sieve lint <FILE> [--page <PAGE>] [--algo]
./sieve diff <OLD_FILE> <NEW_FILE> [--tierlist]

# Daemon & MCP server
./sieve daemon
./sieve mcp --transport stdio
SIEVE_API_TOKEN="secret" ./sieve mcp --transport http --listen 0.0.0.0:8788
```

Global flags: `--config <PATH>` and `--format markdown|json|compact`.

## MCP Tools

1. `sync` - refresh one source or all enabled sources (runs Lua `on_ingest` hooks and outbound webhooks)
2. `query` - offline FTS5 search over local history
3. `brief` - pre-clustered editorial dossier with coverage/blacklist/cooldown gates
4. `graph` - attention graph rankings, 2-hop alpha discovery, and debate SCCs
5. `trends` - surging terms, heavy hitters, and breakout items
6. `perf` - closed-loop own-page distribution telemetry (views/followers breakout, quote/reply ratios, best UTC hours)
7. `content` - add, approve, publish, reject, or list editorial ledger entries
8. `lint` - fail-closed anti-slop, blacklist, and optional `--algo` pre-flight distribution checks
9. `doctor` - 7-check health and completeness audit

## Configuration

Default config path: `~/.config/sieve/sieve.toml` (override with `SIEVE_CONFIG` or `--config`).

- `[[pages]]`: define media pages (`name`, `handle`, `tag`, `recap_window_hours`, `bullet`, `min_followers`, `spotlight_cooldown_days`, optional `rules_file` and `template_dir`).
- `[[sources]]`: define sources (`name`, `kind` = `x_list|x_search|x_user|x_articles|rss|csv_sheet|git_repo`, `target`, `cron`, `tags`, `weight`, `limit`, optional `on_ingest` Lua hook and `[[sources.headers]]`).
- `[[webhooks]]`: outbound HTTPS webhooks (`name`, `url`, `events` = `["alert", "partner_change", "sync_error"]`, optional `secret_env` for HMAC-SHA256 `X-Sieve-Signature`).
- `lint_rules_file`: path to external TOML rules (`forbid_em_dash`, `banned_substrings`, `banned_regexes`, `max_handle_repeats`).

## Hosting

- Set `SIEVE_API_TOKEN` when binding `--listen` to a non-loopback address (`sieve mcp --transport http` refuses unauthenticated non-loopback requests).
- Use `GET /health` for liveness probes and `POST /mcp` with `Authorization: Bearer <token>` for MCP clients.
- See `migrations/postgres.sql` for the PostgreSQL schema mirror.
