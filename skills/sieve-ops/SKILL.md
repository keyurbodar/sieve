---
name: sieve-ops
description: Use sieve CLI and 9-tool MCP server to gather briefs, rank attention, lint drafts, track performance, and manage the editorial ledger.
---

# Operating sieve

## Standard editorial loop
1. Refresh data (or let `sieve daemon` run on cron): `sieve sync`
2. Pull context (0 API calls):
   - Recaps / clusters: `sieve brief <page> <series> [--window 24]`
   - VIP attention / new projects / debates: `sieve graph <tag> --window 168`
   - Surging terms & p90 breakouts: `sieve trends <tag> --window 24`
   - Own-page telemetry: `sieve perf <page> --window 720`
   - Offline FTS5 search or SQL: `sieve query "<fts>"` / `sieve sql "SELECT ..."`
3. Gate every draft before shipping: `sieve lint <file> --page <page> --algo` (must exit 0).
4. Record in ledger so future briefs exclude covered stories and enforce cooldowns:
   ```bash
   sieve content add --page <page> --series <series> --title "<title>" --body "<text>" --item-ids "id1,id2" --handles "h1,h2"
   ```
   Human approves with `sieve content approve <id>` / `sieve content publish <id> --url "<url>"`.

## Automation & webhooks
- Per-source crons run in `sieve daemon` with automatic config hot-reload.
- Configure `[[webhooks]]` in `sieve.toml` (`events = ["alert", "partner_change", "sync_error"]`, optional `secret_env`) to wake external agents or post to Telegram/Discord/n8n on Lua hook alerts, partner sheet deltas, or sync failures.
