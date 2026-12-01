# Templates

Copy-ready files for the setup in this playbook. Every `<…>` is a placeholder to fill in, and every path such as
`/Users/you/…` or `/path/to/planning` is an example to replace.

## What each file is

| File | Goes to | Chapter |
|---|---|---|
| [planning-repo/AGENTS.md](planning-repo/AGENTS.md) | Planning repo root | 2, 3, 8 |
| [planning-repo/CLAUDE.md](planning-repo/CLAUDE.md) | Planning repo root (and a one-line `@AGENTS.md` version in each code repo) | 4, 5 |
| [planning-repo/roadmap.md](planning-repo/roadmap.md) | `docs/roadmap.md`, with the "Where we left off" box | 3, 5 |
| [planning-repo/decision-log.md](planning-repo/decision-log.md) | `docs/decisions/decision-log.md`, one per repo | 3 |
| [claude/settings.json](claude/settings.json) | `.claude/settings.json`: start hook and deny list | 5, 8 |
| [claude/hooks/session-start.sh](claude/hooks/session-start.sh) | `.claude/hooks/session-start.sh` (make it executable) | 5 |
| [claude/commands/where-are-we.md](claude/commands/where-are-we.md), [wrap-up.md](claude/commands/wrap-up.md) | `.claude/commands/` | 5 |
| [memory/](memory/) | Examples of the index and of feedback memories (Claude Code writes the real ones) | 4 |
| [handoffs/_template.md](handoffs/_template.md) | `docs/handoffs/` in the planning repo | 6 |
| [handoffs/_environment-baseline.md](handoffs/_environment-baseline.md) | `docs/handoffs/` | 6 |
| [handoffs/_report-template.md](handoffs/_report-template.md) | `docs/handoffs/` | 6 |
| [handoffs/_audit-template.md](handoffs/_audit-template.md) | `docs/handoffs/` | 7 |
| [tools/agent-check](tools/agent-check) | Source in the planning repo; installed to `~/.local/bin/` | 8 |
| [tools/agent-check.rules](tools/agent-check.rules) | `~/.codex/rules/` (Codex only) | 8, Codex adapter |
| [tools/audit-gate.sh](tools/audit-gate.sh) | Planning repo `tools/`; the first step of your commit script | 7 |

## Adopting in 30 minutes

1. **Planning repo (10 min).** Create it, or pick the repo where you already plan. Copy `AGENTS.md`, `CLAUDE.md`,
   `docs/roadmap.md` and one decision log. Fill in the roles table and the "Where we left off" box.
2. **Session start and end (5 min).** Copy `.claude/settings.json`, the hook and the two commands. Run
   `chmod +x .claude/hooks/session-start.sh`. Start a new Claude Code session: you should get the briefing.
3. **Code repos (5 min).** In each code repo, add an `AGENTS.md` with the Engineer rules (section 7 of the template)
   and a `CLAUDE.md` with one line: `@AGENTS.md`.
4. **Handoffs (5 min).** Copy the four files into `docs/handoffs/`. Fill in the environment baseline's versions,
   test database and wrapper path.
5. **Wrapper (5 min).** Edit the constants at the top of `agent-check`, install it outside every repo, and, for Codex,
   install the rule and check it with `codex execpolicy check`.

Then run one small piece of work through the whole loop: question, handoff, build, audit, commit, wrap-up.

## What to customise first

- **The approval gates** in `AGENTS.md`: add anything in your project that's hard to undo or visible to others.
- **The deny list** in `settings.json`: add anything your shell can reach that reaches production, such as cloud CLIs,
  deploy scripts or a database client with saved credentials.
- **The environment baseline**: your versions, your test database, and the test rules your project has learned.
- **The wrapper's commands**: your test runner and lint command. Add a subcommand only when a handoff needs one.
- **The audit gate**: call it from your commit script, before the tests and again after staging.

The two scripts were checked on macOS with a throwaway repo: the start hook prints the box and catches a session that
didn't wrap up; the audit gate refuses a missing, uncommitted or failed audit, and refuses when the code changed
after the audit. The Codex rule was checked with `codex execpolicy check`. Test them on your own machine before you
rely on them.
