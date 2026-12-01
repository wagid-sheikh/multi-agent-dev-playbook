# Environment baseline for every handoff

Every handoff points to this file by path and tells the Engineer to read it in full and follow it strictly. Don't
paste it into handoffs. Update it here, and every future handoff gets the change.

<!-- Replace every <…> with your project's facts. Keep the section headings. -->

## Environment (don't deviate without asking)

- Language and version: <e.g. Python 3.13, dependencies through Poetry only>.
- Database: <e.g. PostgreSQL 18>. Call its tools by absolute path if an older version sits first in `PATH`.
- Local test database: `<name>`, login `<user>`; the password comes from the Owner's password file. Never ask for
  it, print it or put it in the repo. It is shared by all agents: reuse it, never drop or recreate it.
  - Each test runs in a transaction that is rolled back, and leaves no data behind.
  - A fixture refuses to run unless the connected database is `<name>`.
- Never connect to the dev or production database, or to any server.
- Installing software, creating databases or roles, or starting services needs the Owner's approval first, with the
  reason and the exact commands.

## Commands that leave the sandbox

Use only the Owner's wrapper, by absolute path, as a plain command, typed exactly as below. No `env VAR=…` in front,
no `bash -c` or `zsh -lc` around it, no `>`, `|` or `2>&1` after it, no `cd … &&` before it. Any other form prompts
the Owner and stalls the handoff.

- `/abs/path/agent-check tests [args]`: run tests on the test database only.
- `/abs/path/agent-check gate`: lint, format and type checks.
- `/abs/path/agent-check branch <feat|fix|chore>/<name>`: create your branch from a clean `main` (no push).
- `/abs/path/agent-check sql "<query>"`: one query on the test database, read-only.

Each saves its full output to `.cache/agent-checks/` and prints the log path and a short summary. Read the log for
more; never redirect. Edit repo files with your editing tool; edits inside the repo never need to leave the sandbox.

## Test rules learned the hard way

- Never call a tool from a test unless the project installs it. Tools such as `rg` or `jq` may exist in your session
  and not on the Owner's machine. Use the project's language instead.
- Never let a result depend on the time of day or the machine's time zone. Fix the clock in the test, or take "today"
  from the same source as the code under test.
- Run only the tests the handoff names, plus the gate. The commit script runs the full suite.

## Code quality standard (code we'll maintain for years: readability beats brevity)

- One statement per line; short functions that each do one thing; no duplicated logic.
- Descriptive names in whole words. No single-letter names except trivial loop indices.
- Type hints on every parameter and return value.
- No magic numbers or strings: named constants, with a comment giving the reason or the decision ID.
- A docstring for every module and public function: what it does, inputs, outputs, errors, and what it must never do.
- Comments explain *why* (business rules, edge cases, ordering), never restate the code.
- Formatting is whatever the project's formatter produces.
- No bare `except`; catch the narrowest error, and comment any broad catch.
- Never disable a lint rule or add an ignore comment without the error code and a reason; list each in the report.
- Follow the existing patterns of the module you edit unless they break this standard. If they do, say so in the
  report.

## Permission plan (your first step, before changing anything)

1. Read the whole handoff and every file it names. Work out every permission the task needs, from start to cleanup.
2. **Conflict sweep.** For every function the handoff changes, find every caller and every test or report that reads
   its output. Trace each case through today's code. Collect every gap or conflict, each with your recommended
   answer.
3. Send ONE numbered list. Each item: the exact command, what it touches (path, database and login, host), why, and
   what you'll clean up. Cover out-of-sandbox commands, writes outside the repo, databases, processes started,
   installs (expected: none) and deletions. Say "none" for a category you don't need. Mark wrapper commands as
   "covered by the standing rule". Put every question from the sweep in the same message.
4. Wait for the answer. Approval covers only the listed items, exactly as written.
5. Then go straight through to your report. If something new comes up, stop, collect everything still missing, and
   ask once.
