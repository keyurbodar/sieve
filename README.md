# sieve

Config-driven intel, attention-graph, trend detection, telemetry, and content tracking CLI + MCP server.

All sources, schedules, pages, lint rules, Lua hooks, and webhooks live outside the code in TOML files (`~/.config/sieve/`).

## What it does

- **Ingests everything into one local DB:** X lists/users/searches (via `leech`), RSS/Atom feeds, SEC filings, Google Sheets/CSVs, and Git repos into SQLite WAL + FTS5.
- **Surfaces what actually matters:** VIP-seeded attention graphs, 2-hop discovery, live debate detection, p90 breakout trends, and story clustering.
- **Tracks your own pages:** closed-loop reach, breakout ratio, best posting hours (`sieve perf`), duplicate-story prevention, and pre-flight `--algo` linting.
- **Automates & wakes agents:** per-source cron daemon with config hot-reload, sandboxed Lua 5.1 alert hooks, partner-sheet delta detection, and signed outbound webhooks.

## Install (Linux `x86_64`)

```bash
curl -fsSL https://raw.githubusercontent.com/keyurbodar/sieve/main/install.sh | sh
```

Check your setup:

```bash
sieve sync
sieve doctor
```

## Docs & Agent Guide

- Full CLI commands, 9 MCP tools, TOML config, hosting, and build instructions: [docs/usage.md](docs/usage.md)
- Agent routing and rules: [AGENTS.md](AGENTS.md)
