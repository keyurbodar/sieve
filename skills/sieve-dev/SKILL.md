---
name: sieve-dev
description: Develop, test, and release sieve (Blood 0.0.23) across config, store, ingest, intel, rules, doctor, mcp, and cli.
---

# Developing sieve

## Package map
- `pkg/model`: canonical ADTs (`Item`, `MetricSnapshot`, `Entity`, `Edge`, `ContentItem`, `GraphReport`, `TrendReport`, `PerfReport`, `BriefReport`, `LintReport`, `DoctorReport`, `PartnerChange`).
- `pkg/config`: TOML loader for `sieve.toml` (`[[pages]]`, `[[sources]]`, `[[webhooks]]`) and `lint.toml`.
- `pkg/store`: `linear struct Store` over `bsqlite` WAL + FTS5 + JSON1, read-only SQL guard, curated vs passive entity upserts. Mirror any schema change in `migrations/postgres.sql`.
- `pkg/ingest`: pluggable runners (`x_*` via `leech`, `rss`, `csv_sheet` row & matrix layouts, `git_repo`), partner delta tracking, HMAC-SHA256 outbound webhooks.
- `pkg/intel`: `pkg/graph` VIP-seeded authority/BFS/Tarjan SCC (`graph_analysis.blood`), `pkg/sketch` CountMin/HLL/KLL (`trends.blood`), `UnGraph` story clustering + coverage/blacklist/cooldown gates (`brief.blood`), closed-loop page telemetry (`perf.blood`).
- `pkg/rules`: regex/slop + `--algo` pre-flight linter (`lint.blood`), unified & tierlist diff (`diff_check.blood`), Lua 5.1 hooks (`lua_hooks.blood`), cron (`cron_sched.blood`).
- `pkg/doctor`: 7-check health & completeness audit.
- `pkg/mcp` & `pkg/cli`: 9-tool MCP server (stdio + Bearer-auth Streamable HTTP) and CLI.

## Verification loop (run serially)
```bash
blood check && blood test --all-reaching && blood build sieve.app.main -o ./sieve --release
./sieve doctor
```

## Key invariants
- X ingestion must use `upsert_passive_entities_batch` so it never overwrites curated CSV/sheet `partner_status`, `is_vip`, `is_native`, or `notes`.
- `query_readonly_json` must reject mutating statements, multi-statement `;`, comment-obfuscated `;`, and non-allowlisted parenthesized `PRAGMA`s.
- HTTP Bearer auth must use constant-time comparison (`ct_eq_str`).
