# H-NNN audit, round N

<!-- Save as docs/handoffs/H-NNN-audit-N.md in the planning repo. The commit script reads the Result and Tree lines
     exactly as written: keep their form. Copy the header of the last passing audit. Delete these comments. -->

- **Audited:** uncommitted changes on branch `<branch>` (on `<commit>`) in `<code repo>` against
  `docs/handoffs/H-NNN-<topic>.md`. Read-only, <date>. Built by <agent>. Report: `.cache/hNNN-report.md`.
- **Result:** **Pass.** The Owner may commit. | **Not passed.** <n> fixes required.
- **Tree:** `<40-character tree id, taken after the last check>`
- **Not audited:** <anything out of reach, such as production data; or "nothing">

| Check | Result | Evidence |
|---|---|---|
| Goal and changes | Pass / Fail | <file:line for each change> |
| Cases | Pass / Fail | <each row → its test, and what the test asserts> |
| Must not change | Pass / Fail | <what was compared> |
| Files in bounds | Pass / Fail | <n changed, n new; out of bounds: none> |
| Tests | Pass / Fail | `<log>`: <summary line>, re-run by the Brain after the last edit |
| Gate and lint | Pass / Fail | `<log>`, re-run by the Brain |
| Code standard | Pass / Fail | <where it isn't met, and whether the report says why> |
| Test hygiene | Pass / Fail | <no tool the project doesn't install; no clock or time-zone dependence> |
| Data effects | Pass / n/a | <what each migration does to existing rows> |
| The report | Pass / Fail | <files, checks and questions match the diff; assumptions: none> |

## Fixes required (Not passed only)

### F1. <title> (blocker | required)

- **Cause:**
- **Why it matters:**
- **Fix:**
- **Test:**

## Answers the Brain gave during the build (when it drove the Engineer)

- <item or question> · <answer> · <source> (the Owner may overrule any of these before committing)

## Notes (no change)

- **N1.** <note>

## Handoff corrections

- <anything wrong in the handoff itself; or "none">

## For the Owner

1. Commit this audit in the planning repo (the commit script refuses an uncommitted audit).
2. `<commit command>`. If any file changes after this audit, the tree won't match and it refuses: re-audit.
