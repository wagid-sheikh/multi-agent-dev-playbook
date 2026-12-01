# Adapter: Claude as Engineer

You don't need a second vendor to split the Brain from the hands. A second Claude can build, as long as it really is
a second agent with its own context, its own permissions and no say in decisions. The method doesn't change. This
page covers the Claude Code options, checked against the Claude Code docs in December 2026.

The one rule that matters most here: **the Claude that builds never audits its own work** (Chapter 7). With two
Claudes it's easy to blur, so write down which session is which.

## Separate session or subagent?

| | Separate session | Subagent |
|---|---|---|
| What it is | A second `claude` run, in its own terminal or headless with `-p` | A helper the Brain session starts, defined in `.claude/agents/<name>.md` |
| Context | Its own | Its own context window; it doesn't see the Brain's conversation |
| What comes back | Its report file | A summary, into the Brain's conversation |
| Good for | A full handoff: build, test, report | Narrow jobs: search the code, summarise a log, run one check |
| Watch out | Start it with the two-line handoff prompt, like any Engineer | It's still the Brain's helper. It mustn't build what the Brain will then audit |

For a handoff, use a **separate session**. It gets the handoff file, a branch and its permissions, and it reports
from the template like any other Engineer. Use **subagents** to keep the Brain's own context small: a read-only
search, or a summary of a long test log. Their output stays in their context, and only the summary comes back.

A subagent definition is a Markdown file with a short header:

```markdown
---
name: log-summariser
description: Summarise a test or build log; read-only
tools: Read, Grep
model: haiku
---
Read the log file you're given. Report the failing tests, the first error for each, and the file and line it points
to. No fixes, no opinions, at most 20 lines.
```

## Running the Engineer session without a screen

The Brain can start and continue a Claude Engineer the same way it drives Codex. Start it from the code repo's
folder, or its worktree: `cd /path/to/backend` first.

```bash
claude -p "Read /path/to/planning/docs/handoffs/H-031-export.md and follow the prompt below its line. Start with the permission plan." \
  --output-format json --permission-mode acceptEdits \
  --allowedTools "Bash(/Users/you/.local/bin/agent-check *)"
```

- `--output-format json` returns the result and a `session_id`. Continue the same session with
  `claude -p "<answers>" --resume <session_id>`.
- `--allowedTools` uses the same rule syntax as `settings.json`. Allow the wrapper by absolute path, as in Chapter 8.
  The docs note that a rule like `Bash(safe-cmd *)` doesn't allow `safe-cmd && other-cmd`, which is what you want.
- `--permission-mode acceptEdits` approves file edits without prompting. In a non-interactive run, a call that needs
  approval and isn't allowed is denied, so it fails instead of hanging.
- Give the Engineer its own deny list in the code repo's `.claude/settings.json`: no `git commit`, no `git push`, no
  `ssh`. Deny rules always win over allow rules.

## Worktree isolation

Give the Engineer its own checkout so it never shares a folder with the Brain or another Engineer (Chapter 10):

- `claude --worktree <name>` starts a session in a new git worktree on its own branch.
- A subagent can run in its own temporary worktree with `isolation: worktree` in its header. The docs say that
  worktree branches from your default branch, not from the Brain session's current commit.
- If the app needs a database or a local site, give each worktree its own copy.

## Keeping the Brain's context clean

The point of a second Claude is that the Brain doesn't read what the Engineer read:

- The Brain sees the handoff, the report and the diff, not the Engineer's file reads and test output.
- Long output goes to log files. The report points to them, and the Brain opens a log only when an acceptance check
  needs it.
- One handoff per Brain session (Chapter 6), even when the Engineer is "just another Claude".

## Cost trade-offs

- **Same plan, same limit.** A Claude Engineer uses the same subscription as the Brain. Building is the token-heavy
  part, so you'll reach the limit sooner than with an Engineer on another vendor's plan.
- **Pick the model per role.** The Brain stays on the strongest model for planning and audits. The Engineer often
  does well on a cheaper model, or the same model at lower effort. A subagent for searching or summarising can run on
  the smallest model.
- **Independence costs a little.** A second session re-reads files the Brain already knows. That's the price of an
  audit that isn't the author marking its own work, and it's worth paying.
