# H-NNN: <short title>

<!-- Copy to docs/handoffs/H-NNN-<topic>.md in the planning repo. Fill every <…>. Delete these comments. -->

- **Status:** Drafted by the Brain, <date> | Approved <date> | Building | Audit round N: Pass / Not passed | Merged <commit>
- **Roadmap:** <task ID> (<task name>). **Decisions:** <D-NNN, …>
- **Engineer:** <Codex | Gemini | Claude>. **Auditor:** the Brain, from the planning repo.
- **Branch:** `<feat|fix|chore>/<name>` off `main` (`<commit>`), in `<code repo>`.
- **Short start prompt:** `Read /path/to/planning/docs/handoffs/H-NNN-<topic>.md. Your task is everything below the
  line "Prompt for the Engineer"; the part above it is the Owner's notes. Do not edit that file. Start with its
  Permission plan.`
- **Release (Owner, after the audit passes):** <the exact commands, e.g. `scripts/commit.sh H-NNN "<message>"`>
- **Not in this handoff:** <related work left out, and where it went>

## What you will get

1. <the outcome, in the Owner's words>

## The Brain's design calls (engineering; reasons given so the Owner can disagree)

1. <call>: <reason>

## Engineer rounds

<!-- Filled in only when the Brain drives the Engineer under the standing rule. One line per item:
     item or question · the Brain's answer · source (handoff / decision / code) · class (in limit / Owner). -->

- Session: <id>

---

## Prompt for the Engineer (everything below this line)

You are working in `<code repo>`. Create your branch with `/abs/path/agent-check branch <feat|fix|chore>/<name>`. If
`main` is not at `<commit>` or later, stop and ask. Read `AGENTS.md` first. Then read
`/path/to/planning/docs/handoffs/_environment-baseline.md` in full: it is part of this handoff. Follow it strictly;
where it and this handoff differ, this handoff wins. Confirm in your permission plan that you have read it.
**Do not commit.**

### Stop-and-ask rule

Do not assume, infer or invent anything. If this handoff does not settle something, or the code differs from the
Facts, stop and ask, then continue after the answer. Do not choose a "reasonable" option yourself. This includes any
file outside "Files in bounds".

### Goal

<one or two sentences, testable>

### Facts (checked by the Brain at `<commit>`)

- <files, line numbers, current behaviour, versions>

### Changes

1. <exact change, file by file>

### Must not change

- <behaviour, files and schema that must stay as they are>

### Cases (required for any rule, guard or calculation)

| # | Situation (before → action) | Expected |
|---|---|---|
| C1 | <e.g. no payment → full payment arrives> | <result, or refused with message "…"> |

Cover every way the data can change (add, change, remove, and change while something else is in progress), every
path that writes it (batch job, API, script), and the boundaries (exactly at a limit, one step either side). Every
row becomes a test.

### Tests

New or changed tests in `<path>`. Run only these, one call each: `/abs/path/agent-check tests <test paths>` and
`/abs/path/agent-check gate`. Do not run the full suite; the commit script does that.

### Files in bounds

Created: <paths>, `.cache/hNNN-report.md`. Changed: <paths>. Everything else is read only. Never open, move or delete
git-ignored files (`.env`, backups). Never run `git clean`, `git stash -u` or `git checkout -- .`. Never connect to
any real database or server.

### Acceptance checks

1. The named tests and the gate pass; `git status` shows only files in bounds.
2. <check, and how to show it passed>

### Report (do not commit)

Write `.cache/hNNN-report.md` from `/path/to/planning/docs/handoffs/_report-template.md`, within its length limit.
Then stop. Do not commit.
