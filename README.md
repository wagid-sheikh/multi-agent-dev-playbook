# multi-agent-dev-playbook

A practical playbook for long-running software projects where **Claude is the Brain** (plans, decides with you,
audits) and **other agents are the hands** (Codex, Gemini, or another Claude build to written handoffs).

It comes from running one project this way: a CRM with a frontend, an API and an ETL job, about fifty handoffs in
six weeks, plus a smaller second project. Every rule here started as something that went
wrong.

## The idea in one screen

- **Three roles.** The **Owner** (you) decides, approves and commits. The **Brain** (Claude) debates options, records
  decisions, writes handoffs and audits. The **Engineer** (Codex, Gemini or a second Claude) builds exactly what the
  handoff says and stops to ask instead of guessing.
- **One place for each kind of truth.** Scope, roadmap and decision logs live in a planning repo, with a rule for
  which source wins when two disagree.
- **Sessions resume, they don't restart.** A start hook prints a three-line "Where we left off" box; a wrap-up
  rewrites it.
- **Handoffs are files,** with a stop-and-ask rule, a cases table and a list of files in bounds.
- **Audits are read-only, written to a file,** and tied to the exact code by a tree id. The commit script refuses
  anything else.
- **Permissions are decided once.** A wrapper script makes the common commands safe to pre-approve, so the Engineer
  runs straight through.
- **Lower token use** follows from all of the above.

## The loop

```text
 1. Decide        2. Handoff         3. Build             4. Audit             5. Commit
 Owner + Brain ─► Brain writes  ──►  Engineer builds  ──► Brain checks the ──► Owner commits
 (numbered Q&A)   one brief file     on a fresh branch    uncommitted diff     and releases
                                     and reports            │
                                          ▲                 │ fails
                                          └─────────────────┘
```

## 30-minute quickstart

1. Create a planning repo with `AGENTS.md`, `CLAUDE.md`, `docs/roadmap.md` and a decision log from
   [templates/planning-repo](templates/planning-repo/).
2. Add the session-start hook, `/where-are-we` and `/wrap-up` from [templates/claude](templates/claude/).
3. In each code repo, add an `AGENTS.md` with the Engineer rules and a one-line `CLAUDE.md`: `@AGENTS.md`.
4. Copy the handoff, baseline, report and audit templates from [templates/handoffs](templates/handoffs/).
5. Install the wrapper from [templates/tools](templates/tools/) outside your repos, and allow it by absolute path.
6. Run one small task through the loop, then wrap up and start a new chat with "hi".

Details: [templates/README.md](templates/README.md).

## Contents

| Chapter | Topic |
|---|---|
| [1](docs/01-why-it-breaks.md) | Why long multi-agent projects break |
| [2](docs/02-roles.md) | Roles: Owner, Brain, Engineers |
| [3](docs/03-sources-of-truth.md) | Sources of truth |
| [4](docs/04-memory-layer.md) | The memory layer |
| [5](docs/05-session-lifecycle.md) | Session lifecycle |
| [6](docs/06-handoff-loop.md) | The handoff loop |
| [7](docs/07-audits.md) | Audits |
| [8](docs/08-permissions-and-safety.md) | Permissions and safety |
| [9](docs/09-token-cost.md) | Token cost |
| [10](docs/10-many-repos-parallel-agents.md) | Many repos, parallel agents |
| [11](docs/11-field-notes.md) | Field notes |

Adapters: [Codex](adapters/codex.md) · [Gemini](adapters/gemini.md) (unproven) ·
[Claude as Engineer](adapters/claude-as-engineer.md) · [Templates](templates/README.md)

## Map of this repo

```text
docs/        the eleven chapters
adapters/    tool-specific setup for each kind of Engineer
templates/   copy-ready files: planning repo, Claude Code hook and commands, handoffs, wrapper, audit gate
```

## Credits

The starting point was the HackerNoon article "How I Built a Persistent Memory System for Claude Code": a short
routing index and topic files instead of one flat memory file. This playbook builds on it with roles, handoffs,
audits, permissions and cost discipline for projects where several agents work for months.

Product details (Claude Code, Codex CLI, Gemini CLI, API prices) were checked against the official docs in
December 2026. They change often; check them again before relying on them.

## License

[MIT](LICENSE).
