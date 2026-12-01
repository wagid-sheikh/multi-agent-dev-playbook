# 7. Audits

The Engineer's report says what it did. The audit checks whether that's true. Before anything is committed, the Brain
reads the uncommitted changes against the handoff, re-runs the tests itself, and writes a verdict to a file. Only a
Pass lets the Owner commit.

Of my first 42 handoffs, 13 needed a second audit round. Without the audit, those would have been 13 commits with
something wrong in them.

## Why the Brain audits, not the Engineer

- **The report is a claim.** The Engineer says the tests passed. Did they pass on the final code, or before the last
  edit? The Engineer is marking its own work.
- **The Brain wrote the handoff.** It knows what each line meant, including the design calls the Owner agreed to.
- **Fresh eyes.** The Engineer has spent an hour inside the code. The Brain reads the diff cold, the way a reviewer
  would.

## When an audit is mandatory

My rule: an audit is mandatory whenever the change touches a shared area (the database schema, code another agent
also edits, configuration, anything that runs in production), and it's re-run if anything changes after it. In
practice almost every handoff touches one, so every handoff gets an audit.

## The audit is read-only

The Brain doesn't fix code during an audit. It reads, runs checks, and writes findings. Fixes go back to the
Engineer. If the Brain edited the code itself, nobody would audit the Brain's edits, and the Engineer's report would no
longer describe the code being committed.

## What the Brain checks

Every row needs evidence: a `file:line`, a command and its output, or a log path. "Looks fine" isn't evidence.

| Check | What the Brain looks for |
|---|---|
| **Goal and changes** | Each change in the handoff is there, file by file, and does what was asked |
| **Cases** | Every row of the cases table has a test, and the test asserts the expected result |
| **Must not change** | The listed behaviour, files and schema are untouched |
| **Files in bounds** | Every changed or new file is on the handoff's list, or was approved in a logged answer |
| **Tests** | Re-run by the Brain on the final code. A log from before the last edit doesn't count |
| **Gate and lint** | The project's lint and type checks pass, re-run on the final code |
| **Code standard** | The baseline's standard is met, or the report says where and why it isn't |
| **Test hygiene** | No test calls a tool the project doesn't install; no result depends on the clock or time zone |
| **Data effects** | What each migration does to rows that already exist |
| **The report** | Files, checks and questions match the diff. Assumptions: "none" |

Write down what wasn't audited, too. If production data was out of reach, say so in the header. Then nobody reads a
Pass as covering it.

## Re-run, don't trust the log

The Engineer's test log is evidence of something, just not always of the final code. In one audit the Engineer's gate
log was older than its last test edit. The re-run passed, but it might not have.

Re-run at least the handoff's named tests. Run the **whole suite** when the change adds a rule that every writer must
meet: a new NOT NULL column, a foreign key or a trigger across many tables. I once passed an audit on the named batch
of tests. The commit's full-suite run then failed on four test fixtures in folders the batch skipped, and one of them
hid a real business question.

Two test traps are worth checking in every audit, because they pass for the Engineer and fail for you:

- **A tool that exists only in the agent's sandbox.** A test called a search tool the agent had and my Mac didn't.
- **The clock.** A test failed only between midnight and 05:30 local time, when the UTC date and the local date
  differ. I usually commit at night.

Each of those cost me a failed commit run of about twenty minutes. Both checks are now in the environment baseline
(Chapter 6) as well as in the audit.

## Findings, fixes and rounds

Each audit round is its own file, committed next to the handoff: `H-NNN-audit-1.md`, then `-audit-2.md`, and so on. A
round that doesn't pass lists its findings:

```markdown
### F1. Refund path skips the receipt (blocker)

- **Cause:** `refund()` returns before `write_receipt()` when the order is already closed.
- **Why it matters:** case C3 expects a receipt; the test for C3 only checks the order status.
- **Fix:** write the receipt before the early return.
- **Test:** extend the C3 test to assert one receipt row.
```

Every finding has a cause, a reason, a fix and a test, so the Engineer can act on it without asking. Two more
sections go in every audit:

- **Notes (no change):** things worth knowing that don't block the commit.
- **Handoff corrections:** anything wrong in the handoff itself. This feeds the Brain's self-check from Chapter 6. If
  the same kind of correction shows up twice, the self-check gets a new line.

The loop: the Engineer fixes the findings in the same session, and the Brain audits again as a new round, in a new
file. **At most three rounds.** If a third round fails, it stops and goes to the Owner, because by then the handoff is
usually what's wrong, not the code.

When the Brain drives the Engineer (Chapter 6), the passing audit also lists every answer the Brain gave during the
build, so the Owner can overrule any of them before committing.

## The pass header a script can verify

The top of every audit has a fixed shape:

```markdown
# H-NNN audit, round 2

- **Audited:** uncommitted changes on branch `feat/export` (on `a1b2c3d`) against `docs/handoffs/H-NNN-export.md`.
  Read-only, 14 Mar.
- **Result:** **Pass.** The Owner may commit.
- **Tree:** `<40-character tree id>`
- **Not audited:** nothing
```

The `Result` and `Tree` lines are for a machine. My commit script refuses to commit unless:

1. the newest audit file for that handoff is committed in the planning repo, with no unsaved edits;
2. its `Result` line starts with `**Pass`;
3. it has a `Tree` line;
4. the code being committed has exactly that tree id (next section).

The strict format is the point. A human can read "looks good to me, ship it" as a pass, but a script can't check it.
It cuts both ways: one audit of mine was missing its `Result` line and stopped the commit. Now every audit copies the
header of the last passing one.

## Re-audit when the tree changes

An audit is about one exact set of bytes. If anything changes afterwards, even one line, even a fix by the Owner, the
audit no longer covers it. Re-audit. A re-audit of a small change takes minutes; a bad commit takes much longer.

To make that checkable, the Brain records a fingerprint of the working tree after its last check. Git can compute one
without touching your files or your staging area:

```bash
# Tree id of everything `git add -A` would commit (tracked and untracked; ignored files excluded).
# Uses a throwaway index, so the real index and the files are not touched.
tree_id() {
  local index
  index="$(mktemp)"; rm -f "$index"
  GIT_INDEX_FILE="$index" git read-tree HEAD
  GIT_INDEX_FILE="$index" git add -A
  GIT_INDEX_FILE="$index" git write-tree
  rm -f "$index"
}
```

The commit script computes it again before committing. If it differs from the audit's `Tree` line, it stops with
"the code changed after the audit". It checks once more after staging (`git write-tree` must give the same id), and
if a formatter in the pre-commit run touched anything, it stops there as well. What gets committed is exactly what
was audited.

## Try it

1. Copy the audit template from [templates/handoffs](../templates/handoffs/).
2. After your next handoff, ask the Brain for a read-only audit written to a file, with the `Result` and `Tree` lines.
3. Before committing, compute the tree id and compare it with the audit. Then put that comparison in a script.
4. Keep the "Handoff corrections" for a month. They show where your handoffs are weak.

Next: [8. Permissions and safety](08-permissions-and-safety.md)
