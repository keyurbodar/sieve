# Working with sieve

`sieve` is a Blood (`0.0.23`), 100% config-driven media intelligence, attention-graph, performance telemetry, and editorial ledger CLI + MCP server.

| Task | Read |
|---|---|
| Edit Blood code, store, graph/trends/perf, rules, or MCP | [skills/sieve-dev/SKILL.md](skills/sieve-dev/SKILL.md) |
| Operate `sieve` CLI / MCP as an agent or editor | [skills/sieve-ops/SKILL.md](skills/sieve-ops/SKILL.md) |

## Hard rules
- Never hardcode URLs, X list IDs, page handles, ecosystem names, categories, or editorial rules in `.blood` files. Everything belongs in `~/.config/sieve/`.
- Never run `blood check`, `blood test`, or `blood build` in parallel (shared store).
- Run `blood check && blood test --all-reaching` and `sieve doctor` before finishing changes.
