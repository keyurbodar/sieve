# sieve Usage, Config & Hosting

## CLI Commands

```bash
# Ingestion & SQL
sieve sync [SOURCE]
sieve daemon [--tick-sec 30]
sieve query "<fts_query>" [-n 20]
sieve sql "SELECT source_name, COUNT(*) AS n FROM items GROUP BY source_name"

# Intelligence & Telemetry
sieve graph <TAG> [--window 168]
sieve trends <TAG> [--window 24]
sieve perf <PAGE> [--window 720]
sieve brief <PAGE> <SERIES> [--window 24]

# Content tracking & linting
sieve content add --page <PAGE> --series <SERIES> --title "<TITLE>" --body "<BODY>" [--item-ids id1,id2] [--handles h1,h2]
sieve content approve <ID>
sieve content publish <ID> --url "<URL>"
sieve content reject <ID>
sieve content list [--page <PAGE>] [--status draft|approved|published|rejected]
sieve lint <FILE> [--page <PAGE>] [--algo]
sieve diff <OLD_FILE> <NEW_FILE> [--tierlist]

# Health & MCP
sieve doctor
sieve mcp --transport stdio
SIEVE_API_TOKEN="secret" sieve mcp --transport http --listen 0.0.0.0:8788
```

Global flags: `--config <PATH>` and `--format markdown|json|compact`.

## MCP Tools (9)

1. `sync` - refresh one source or all enabled sources (runs Lua hooks and webhooks)
2. `query` - offline FTS5 search over local history
3. `brief` - pre-clustered brief with covered-item, blacklist, and cooldown gates
4. `graph` - VIP-seeded attention graph, 1-hop/2-hop discovery, and debate clusters
5. `trends` - surging terms, distinct-author breadth, and p90 breakout items
6. `perf` - own-page reach, breakout ratio, quote/reply ratios, and best UTC hours
7. `content` - add, approve, publish, reject, or list tracked posts
8. `lint` - anti-slop, blacklist, and optional `--algo` pre-flight checks
9. `doctor` - 7-check health audit

## Config (`~/.config/sieve/sieve.toml`)

Override path with `SIEVE_CONFIG` or `--config`:
- `[[pages]]`: page names, handles, tags, recap windows, bullet style, follower floor, cooldown days.
- `[[sources]]`: `x_list`, `x_search`, `x_user`, `x_articles`, `rss`, `csv_sheet`, `git_repo`, per-source `cron`, optional `on_ingest` Lua script and headers.
- `[[webhooks]]`: outbound HTTPS webhooks (`events = ["alert", "partner_change", "sync_error"]`, optional `secret_env` for HMAC-SHA256 `X-Sieve-Signature`).
- `lint_rules_file`: external TOML ban list.

## Hosting

- Set `SIEVE_API_TOKEN` when binding `--listen` beyond localhost (`GET /health` for probes, `POST /mcp` with `Authorization: Bearer <token>`).
- PostgreSQL schema mirror: `migrations/postgres.sql`.

## Build from source

Requires `blood` (`0.0.23`) and Clang 16+:

```bash
blood test --all-reaching
blood build sieve.app.main -o ./sieve --release
```
