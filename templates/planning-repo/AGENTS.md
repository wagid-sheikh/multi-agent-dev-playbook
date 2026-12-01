# AGENTS.md: working rules

Rules for everyone working in this project: the Owner, the Brain (Claude) and every Engineer (Codex, Gemini or another
Claude). Read before doing anything.

## 1. Roles and repos

| Role | Who | Does | Never does |
|---|---|---|---|
| Owner | <name> | Decides business questions, approves, commits, releases, touches production | Relays messages, makes routine engineering calls |
| Brain | Claude, in this repo | Debates options, records decisions, writes handoffs, audits, keeps the roadmap current | Edits code repos, commits, touches production |
| Engineer | <Codex / Gemini / Claude> | Builds exactly what the handoff says, runs its own tests, reports | Decides scope or business rules, guesses at gaps, commits |

| Repo | Holds | Never holds |
|---|---|---|
| `<planning repo>` (this one) | Scope, roadmap, discussion, cross-repo decisions, handoffs, audits | Code for other repos |
| `<code repo>` | Code, migrations, tests, its own decision log, `AGENTS.md`, `CLAUDE.md` | Debate |

All debate happens here. Each decision is recorded once, in the log of the repo it affects. Shared files (migrations,
models, config) need a decision first, and only one agent works on them at a time.

### The handoff loop

1. Decide here (numbered question, options, recommendation; the Owner picks).
2. The Brain writes `docs/handoffs/H-NNN-<topic>.md` from `_template.md`.
3. The Engineer builds on a fresh branch and reports. It does not commit.
4. The Brain audits the uncommitted changes, read-only, to `H-NNN-audit-N.md`. Re-audit if anything changes.
5. Only after a Pass does the Owner commit.

**Standing exception:** <none yet. If the Brain may drive the Engineer, write the rule here: what it may approve,
what it may answer, what always stops for the Owner, how answers are logged.>

## 2. Sources of truth (in order)

1. `docs/project-scope.md`: approved scope; changes only through its change log.
2. Production state, inspected through read-only scripts the Owner runs. The local copy is not authoritative.
3. Code over docs.

The live plan is `docs/roadmap.md`. It tracks progress and never overrides the sources above. Every finding states its
source and date: `[prod <date>]`, `[local <date>]`, `[code <commit>]`, `[doc]`, `[Owner <date>]`.

## 3. Approval gates: explicit Owner approval, every time

Approval in one context doesn't carry over to another.

- Any write to any database, production or local: data, schema, roles, grants.
- Any change in a code repo by the Brain.
- Any commit, push, branch, pull request or tag.
- Edits to the scope document, beyond recording an approved decision.
- Installing or upgrading dependencies; deleting or overwriting existing files.
- Anything outward-facing: publishing, external services, DNS, server configuration.

## 4. Secrets and production

- Agents hold no production credentials. Production is checked only through read-only scripts the Owner runs.
- Local inspection runs only inside read-only transactions.
- Never print, copy or commit secret values. Refer to key names only.

## 5. Decisions

- Every decision is a numbered question with options and a recommendation.
- It's recorded as `Proposed`. Only the Owner changes it to `Approved` or `Rejected`.

## 6. Honesty

- Never claim a file, table, commit or result exists without having created or checked it.
- Say which things are **done**, **drafted (unapproved)** and **proposed (not started)**.
- If sources disagree, stop and ask. Don't pick one silently.

## 7. Engineers

- Stop and ask when the handoff doesn't settle something. Don't choose a "reasonable" option yourself.
- Permission plan first: one numbered list of everything that needs approval, then straight through.
- Commands that leave the sandbox go only through `/abs/path/agent-check`, typed exactly: absolute path, plain
  command, no `env` prefix, no shell wrapper, no redirect or pipe.
- Stay inside the handoff's files in bounds. Do not commit. Finish with the report from the template.
