# 8. Permissions and safety

An agent that asks permission every few minutes wastes your day. An agent that never asks will one day do something
you can't undo. This chapter is about getting both: a short list of things that always stop for the Owner, and a
setup where everything else runs without a prompt because it's safe by construction, not because you said yes.

## Approval gates: what always needs the Owner

Write the list down in `AGENTS.md`, so every agent reads the same one. Mine:

| Always needs the Owner | Why |
|---|---|
| Any write to any database, production or local: data, schema, roles, grants | Hard to undo, and the local one is often shared |
| Any change in a code repo by the Brain | The Brain plans and audits; the Engineer builds (Chapter 2) |
| Any commit, push, branch, pull request or tag | The commit is the Owner's checkpoint after the audit |
| Edits to the scope document, beyond recording an approved decision | Scope changes are business decisions |
| Installing or upgrading dependencies; deleting or overwriting files | Supply chain risk, and lost work |
| Anything outward-facing: publishing, external services, DNS, server configuration | Other people see it, and it may be cached for good |

Two rules go with the list:

- **Approval doesn't carry over.** "Yes, run the migration" covers that migration, now. It doesn't cover the next
  one, or the same one on another database. Agents are very good at reading a past yes as a general yes.
- **Exceptions are written down, or they don't exist.** If you want an agent to skip a gate, approve it as a standing
  rule with exact limits (last section). A habit isn't a rule.

## Why the Engineer keeps asking

Engineering agents run in a sandbox. That's good, but a typical sandbox also blocks things a normal build needs. Mine
blocked three: connecting to the local test database, writing inside `.git` (so no new branch), and starting a
browser for PDF rendering. Each one meant a prompt, and each prompt waited for me, sometimes for hours.

The obvious fix, widening the sandbox or approving the whole shell, swaps a slow agent for an unsafe one. The fix that
worked is a wrapper.

## A wrapper script so Engineers never prompt

The idea: one small program that does exactly the outside-the-sandbox jobs the Engineer needs, checks its own
arguments, and nothing else. Then you allow that one program, and nothing more, to run without a prompt.

Mine has seven subcommands:

| Subcommand | What it does | Its limits |
|---|---|---|
| `tests [args]` | Run the test suite | Test database only; the repo's `.env` is ignored |
| `gate` | Run the lint and type checks | None needed |
| `branch <name>` | Create a local branch from `main` | `feat/`, `fix/` or `chore/` names only; clean `main` only; never pushes |
| `samples <id>` | Run the agent's throwaway render script for one handoff | Fixed folder and file names; no symlinks |
| `migrate` | Upgrade the test database to the latest migration | Test database only; never downgrades |
| `sql "<query>"` | Run one query | Test database only, in a read-only session |
| `audit` | Check dependencies for known vulnerabilities | Read-only |

The design rules that make it safe:

- **Fixed subcommands, checked arguments.** Branch names must match a pattern. The database connection details are
  constants in the script, and it clears the environment variables that could point the connection somewhere else.
  Anything unexpected is refused with exit code 2 and a reason. The Engineer reports the refusal; it doesn't work
  around it.
- **No secrets in the script.** The test database password comes from the usual password file, never from the
  script or its output.
- **Log everything, show a little.** Each run saves its full output to a git-ignored log folder. On screen it prints
  the log path, a short summary (the last few lines on success, the failures on failure) and the exit code. Test
  output is long, and every line the agent reads costs tokens (Chapter 9).
- **The installed copy lives outside every repo.** The source is versioned and reviewed in the planning repo. You
  install it into a folder in your home directory that no agent can write to, for example `~/.local/bin`. If the
  allowed program lived inside a repo, the Engineer could edit it and so change what it's allowed to do.
- **Allow it by absolute path only.** A rule that allows the bare name `agent-check` also matches a file of that name
  that an agent creates anywhere. Name the full path, and list the subcommands.

With Codex, the allow rule is a small rules file (the [Codex adapter](../adapters/codex.md) has the details):

```python
prefix_rule(
    pattern = ["/Users/you/.local/bin/agent-check", ["tests", "gate", "branch", "samples", "migrate", "sql", "audit"]],
    decision = "allow",
    match     = ["/Users/you/.local/bin/agent-check gate"],
    not_match = ["agent-check gate", "/Users/you/.local/bin/agent-check push"],
)
```

The `match` and `not_match` lines are tests. Check them offline before you trust the rule.

**The agent must type the command exactly.** Absolute path, plain command. No `env VAR=...` in front, no
`bash -c '...'` around it, no `>`, `|` or `2>&1` after it, no `cd ... &&` before it. Any of those turns it into a
different command, the rule no longer matches, and you get a prompt again. Put that sentence in the environment
baseline (Chapter 6). It took me several handoffs to learn that agents add these by habit.

Be honest about what the wrapper doesn't do. `tests` runs test code the Engineer wrote, outside the sandbox. That's
the same as clicking "yes" on the prompt. The protection is the audit (Chapter 7), which reads that code before
anything is committed.

The result: the permission plan from Chapter 6 shrinks to "covered by the standing rule" plus the odd real question.
Add a subcommand only when a handoff needs one and you've approved it. Mine started with two and grew to seven over
two weeks.

### Fail, don't hang

When the Brain runs the Engineer without a screen, nobody is there to answer a prompt. Set the Engineer's approval
policy so that a command outside the rules **fails at once** instead of waiting. A failure shows up in the log and
the Brain can deal with it. A hang just burns time until someone notices.

## Deny lists for the Brain

The Brain needs guard rails too, and the risk is quieter. Claude runs in your terminal, as you. Anything your shell can
reach, it can reach.

I found this out the hard way. My normal SSH key worked from Claude's shell, so some production checks had run
without me running them. My own rule said agents never touch production; the setup let them. Nothing broke, but the
rule was only as strong as Claude remembering it.

The fix took two minutes. Claude Code reads a project `.claude/settings.json`, and its `deny` list blocks commands
before they run:

```json
{
  "permissions": {
    "deny": [
      "Bash(ssh)", "Bash(ssh *)", "Bash(/usr/bin/ssh *)",
      "Bash(scp *)", "Bash(/usr/bin/scp *)",
      "Bash(sftp *)", "Bash(/usr/bin/sftp *)",
      "Bash(rsync *)", "Bash(/usr/bin/rsync *)"
    ]
  }
}
```

List both the plain name and the full path. Commit the file, so the rule travels with the repo and isn't one
person's local setting.

Know the limits of a deny list. It matches the command Claude types. A script that calls `ssh` inside it isn't
caught. That's why the approval gates still say the Brain never runs release or server steps, even through a script.
The deny list is a seat belt; the written rule still applies.

Ask yourself what else your shell can reach that you wouldn't hand to a new contractor on day one: cloud CLIs that are
already logged in, a database client with a saved production password, a deploy script. Each of those is a line in
the deny list, or a credential that shouldn't be on that machine.

## Secrets and production: read-only, Owner-run checks

- **Agents hold no production credentials.** Not the Brain, not the Engineer.
- **Production is inspected through read-only scripts the Owner runs.** The Brain writes the script, the Owner reads
  it, runs it and pastes the output back. Make each one a single script with one output: one run, one copy, one
  paste. Five separate queries means five round trips of your time.
- **Local databases are read only by default.** Any inspection runs inside a read-only transaction, with
  `default_transaction_read_only=on` set for the session, not trusted to the query.
- **Name secrets, never show them.** Agents refer to key names (`DATABASE_URL`, the password file), never the values.
  They never print, copy or commit `.env` files, tokens or keys, and no API or document exposes stored credentials.
- **The local copy is not production.** A dev database on your laptop drifts. Never let an agent infer production
  state from it (Chapter 3).

When the Owner-run step becomes a daily chore, you can automate it without giving an agent access. I wanted the
server's morning reports in front of Claude at session start, without pasting them. The server now saves the reports
to fixed files, and a dedicated SSH key on my laptop is limited on the server to one forced command: print those
files. No shell, no database, no other file. The session-start hook (Chapter 5) uses that key, and Claude's own shell
still can't use SSH at all. Give the narrowest access that does the job, and give it to a script, not to the agent.

## Standing exceptions, written down

Every rule in this chapter has a cost, and sometimes the cost is too high. When it is, don't relax the rule quietly.
Write a standing exception, with:

- **What it allows**, exactly: commands, files, questions.
- **What it never allows**, exactly.
- **What still stops for the Owner**, and the tie-break: "when unsure, it's the Owner's".
- **How it's logged and reviewed**, so you can check it after the fact.
- **A trial first.** Approve it for one piece of work, review, then keep, change or drop it.

I have two. The first is the restricted report key above. The second is the rule from Chapter 2 that lets Claude run
the Engineer and answer its permission plan. Over its five-handoff trial, Claude answered 38 of 41 permission items.
Four things stopped for me: two rightly, one because of a gap in Claude's own handoff, and one that was within the
limits and should have been Claude's. That review is why I kept the rule, and why the "when unsure" line stays in it.

Keep every exception in the decision log, and name each one in `AGENTS.md` next to the gate it relaxes. An agent
reading the gates should see the exceptions in the same place.

## Try it

1. Write your approval gates into `AGENTS.md`. Ask your agents to repeat them back at the start of the next session.
2. List the commands your Engineer asked permission for last week. Put the safe, repeated ones behind a wrapper
   script, installed outside the repos and allowed by absolute path.
3. Run `ssh`, your cloud CLI and your database client from the Brain's shell. Anything that reaches production goes
   in the deny list.
4. For every exception you already allow in practice, write it down with its limits, or stop allowing it.

Next: [9. Token cost](09-token-cost.md)
