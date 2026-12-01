# H-NNN report

*Limit: 60 lines. One line per check, with its log path. No command lists, no narration, no repeated text. A fix
round adds a `## Round N` section of at most 20 lines, starting with `- **Fixed by:** <agent>`; earlier sections stay
as they are.*

- **Engineer:** <agent>. **Date:** <YYYY-MM-DD>
- **Branch:** `<feat|fix|chore>/<name>`, based on `<commit>`. **Nothing committed.**
- **Migrations added:** none | `<revision>` (<what it does to existing rows>)

## Files changed

| File | Change (one line) |
|---|---|
| `<path>` | <what and why> |

## Acceptance checks

| # | Result | Evidence (log path and summary line, or file:line) |
|---|---|---|
| 1 | Pass / Fail | `.cache/agent-checks/<log>`: <summary line> |

## Code quality standard

- <where it could not be met, and why; or "met">

## Questions asked and answers

- <question>: <answer, and who gave it>

## Assumptions made

- <expected: none>

## Not done or not met

- <anything from the handoff not completed, and why>
