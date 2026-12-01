# Adapter: Codex CLI as Engineer

This is the setup I use every day. Codex builds; Claude plans and audits. Commands were checked against Codex CLI
0.172 in December 2026, so check `codex --help` on your version.

## Instruction file: AGENTS.md

Codex reads `AGENTS.md` in the repo automatically. Put everything an Engineer must follow there: the roles, the
approval gates, the stop-and-ask rule, "do not commit", and the exact form for wrapper commands (below). The
handoff's "Read first" section points to it, and to the environment baseline, by path.

If Claude also works in that repo, add a `CLAUDE.md` with one line, `@AGENTS.md`, so both agents read the same rules
(Chapter 4).

## Sandbox and approval

Pick the sandbox for each run:

| Setting | Use | Why |
|---|---|---|
| `-s workspace-write` | The normal build | Codex can edit files in the repo and run commands, sandboxed |
| `-s read-only` | Testing the mechanics, or a review | Nothing gets written |
| `danger-full-access` | Never | It removes the sandbox |

On macOS the sandbox blocks some things a build needs: connecting to a local database, writing inside `.git` (so no
new branches), and starting a browser. Don't widen the sandbox for those. Put them behind the wrapper (Chapter 8).

Never pass `--dangerously-bypass-approvals-and-sandbox` or `--add-dir`. And never use `--approve-for-me` when Claude
is driving: approvals go through the standing rule (Chapter 2), not an automatic reviewer.

## Allow-listing the wrapper

Codex reads rules files from `~/.codex/rules/`. A `prefix_rule` with `decision = "allow"` runs a matching command
outside the sandbox without asking:

```python
# ~/.codex/rules/agent-check.rules (the Owner installs this file; agents can't write to ~/.codex)
prefix_rule(
    pattern = [
        "/Users/you/.local/bin/agent-check",
        ["tests", "gate", "branch", "sql"],
    ],
    decision = "allow",
    justification = "Owner-owned wrapper: test DB only, read-only SQL, lint, local branch",
    match = [
        "/Users/you/.local/bin/agent-check gate",
        "/Users/you/.local/bin/agent-check tests tests/api -q",
    ],
    not_match = [
        "agent-check gate",                                 # bare name: could be any file called that
        "/Users/you/projects/backend/agent-check tests",    # a copy inside a repo
        "/Users/you/.local/bin/agent-check push",           # not a listed subcommand
    ],
)
```

Check it offline before you trust it:

```bash
codex execpolicy check --pretty --rules ~/.codex/rules/agent-check.rules -- /Users/you/.local/bin/agent-check gate
```

Restart Codex after changing rules; they load at startup.

**The exact-form rule.** The pattern matches the command as typed. Put this in `AGENTS.md` and the environment
baseline:

> Run out-of-sandbox commands only through `/Users/you/.local/bin/agent-check`, typed exactly: absolute path, plain
> command. No `env VAR=…` in front, no `zsh -lc` or `bash -c` around it, no `>`, `|` or `2>&1`, no `cd … &&`. Edit
> files with `apply_patch`; edits inside the repo never need to leave the sandbox.

Codex adds those wrappers by habit. Each one turns a pre-approved command into a prompt.

## Running without a screen

When Claude drives Codex (Chapter 6), it starts it in the background from its own shell:

```bash
codex exec -C /path/to/backend -s workspace-write -c approval_policy="never" \
  --json -o .cache/h031-codex-last.md \
  "Read /path/to/planning/docs/handoffs/H-031-export.md and follow the prompt below its line. Start with the permission plan." \
  < /dev/null > .cache/h031-codex-events.jsonl
```

- **`approval_policy="never"`** makes a command outside the rules fail at once instead of waiting for a prompt
  nobody will see.
- **`--json`** writes one event per line; the session id is in the first event. **`-o`** writes Codex's last message
  to a file, which is where the permission plan, a question or the report ends up.
- **`< /dev/null`** matters. Without it, `codex exec` waits for input on stdin and looks hung.
- **Continue the same session** with the answers or the audit findings:

  ```bash
  codex exec resume <session-id> "Answers: 1 approved as written. Q1: use the existing date helper (handoff, Facts)." < /dev/null
  ```

- Model and reasoning effort come from your Codex config. Leave them there rather than in each command.

Test the mechanics once before the first real handoff: a read-only run, one wrapper command, one blocked network
command (it should fail, not hang), and one resume.

## Start prompt and report

The start prompt stays two lines and points to the handoff file (Chapter 6). The handoff tells Codex to:

1. Read `AGENTS.md`, the environment baseline and every file the handoff names.
2. Send a permission plan: every command, what it touches and why, plus every question from the conflict sweep.
3. Build, run only its own tests and the gate through the wrapper.
4. Write the report from the template, at most 60 lines, and stop. **Nothing committed.**

## Known quirks

- **Wrapper commands prompt anyway.** Almost always the exact-form rule: an `env` prefix, a shell wrapper or a pipe.
- **The sandbox's tools aren't your tools.** Codex once wrote a test that called a search tool that existed only in
  its own environment. The test passed for Codex and failed at commit. The baseline now says: never call a tool from
  a test unless the project installs it.
- **Long test output burns tokens.** Have the wrapper save the full log and print a summary.
- **Codex keeps going.** Left alone, it picks a "reasonable" answer to a gap. The stop-and-ask rule has to be in the
  handoff, in those words, every time.
- **Running Codex from Claude's shell on macOS.** Sandboxes can't always be nested. In my setup `codex exec` ran from
  Claude Code's shell with no extra permission, but if yours fails, that's the first thing to check.
