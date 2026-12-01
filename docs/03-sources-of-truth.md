# 3. Sources of truth

Agents forget. Documents don't, but they disagree with each other. A long project needs a short answer to two
questions: **where does each kind of fact live, and which one wins when two disagree?** This chapter answers both.

## One home for each kind of fact

| Kind of fact | Lives in | Changes how |
|---|---|---|
| What we're building, and in what order | **Scope document** | Only through its change log, after an approved decision |
| Where we are now, what's next, who's waiting | **Roadmap** | Updated every session, at wrap-up |
| Why we chose X over Y | **Decision log**, one per repo | New entry per decision; only the Owner approves |
| How an agent should behave | `AGENTS.md` / `CLAUDE.md` | Edited by the Brain, approved by the Owner |
| What the system actually does | **The live system and the code** | Read, never assumed |
| What we did on a past task | Handoffs, audits, session notes | Written once, then left alone |

Each fact gets one home. If you catch yourself writing the same fact in two places, pick one and link to it from the
other.

## The scope document

The scope document says what you're building and the phase plan. It's the slowest-moving file in the project, and
that's deliberate. It ends with a **change log**: a version number, the date, the decision that caused the change and
the sections it affected.

The rule: **the scope changes only when the Owner approves a decision that changes it.** The Brain may record an
approved change. It may not "tidy up" the scope on its own. Without this rule, scope drifts one helpful edit at a time.

## The roadmap

The roadmap is the live plan. Three things make it work.

**1. A "Where we left off" box at the top, three lines long.**

```markdown
## Where we left off

<!-- where-we-left-off:start -->
- **Now:** 2.4 (billing export): handoff drafted, not started. Next: Owner reviews it, then "start".
- **Waiting on:** Owner: approve the export file format; run the backup restore test by Friday.
- **Last session:** 14 Mar (twelfth): settled the export format question, drafted the handoff.
<!-- where-we-left-off:end -->
```

The comment markers let a script pull the box out at the start of each session, so Claude reads three lines instead
of the whole file. Chapter 5 shows the script. Keep it to three lines. When it grows, the extra belongs in the task
tables.

**2. Permanent task IDs.** Every task gets an ID like `2.4`: the stage, then a number. IDs never change and are
never reused. A dropped task stays in the table, marked *Dropped*. Put IDs in commit messages, so `git log` shows
which task each commit belongs to.

One rule I added later: **always write an ID with its name**, as in "2.4 (billing export)". A bare "2.4" means
nothing to a human three weeks on, and it makes the agent guess too.

**3. A Parked table.** New ideas go to a Parked table with their own IDs (`P.1`, `P.2`…), not into the current task.
This is the cheapest scope control I know. The idea is safe, and the current task stays the size it was.

## Decision logs and numbered questions

Every decision starts as a **numbered question** in the chat, with options and a recommendation first:

> **Q42. Where should the export run?**
> A. In the nightly job (recommended): it already has the data loaded.
> B. On demand from the web app.

The Owner answers "Q42 A". The Brain then writes a log entry:

```markdown
### D-017: Export runs in the nightly job
- **Status:** Approved
- **Raised:** 2026-03-14 by Claude
- **Context:** …
- **Options:** 1. … 2. …
- **Recommendation:** Option 1.
- **Owner decision:** Approved, 2026-03-14 (Q42 A).
- **Scope impact:** none.
```

Three rules:

- **Only the Owner changes a status** to Approved or Rejected. A plan, a draft or an agent's "sounds good" is never
  approval.
- **One log per repo,** in the repo the decision affects, because that's where the agents working on it will look.
  A decision that affects two repos is written in full in one log and cited by ID in the other.
- **Check before you ask.** Before the Brain asks a question, it searches the logs and past answers. Re-asking a
  settled question is the most expensive mistake in this chapter: it costs the Owner's time *and* the tokens to
  debate it again.

## Which source wins

When two sources disagree, use a fixed order:

1. **Approved scope.** What the Owner decided to build.
2. **The live system.** The production database and server state.
3. **The code.** What the repo actually does.
4. **Documents.** Including handoffs, plans and READMEs.

The roadmap tracks progress. It doesn't override any of these.

Two traps I hit:

- **The dev database is not production.** Mine was weeks stale. Claude once inferred production state from it, and
  was wrong. Now the rule says: never infer production from dev. Production is checked only through read-only scripts
  the Owner runs.
- **Migrations don't tell the whole story.** Some production tables had been changed by hand. Confirm from the live
  catalog before you rely on a migration file.

And one rule for the agent: **if two sources conflict, stop and ask.** Don't pick one quietly.

## Tag every fact with its source

Every finding the Brain writes carries a tag saying where it came from and when:

```text
[prod 2026-03-14]       the Owner ran a read-only check on production
[dev 2026-03-14]        the local dev copy (not authoritative)
[code a1b2c3d]          read from the code at this commit
[doc]                   read from a document
[Owner 2026-03-14]      the Owner said so
```

Tags cost a few characters and save whole sessions. When a fact turns out wrong, you can see at once whether it came
from stale dev data or an old document. Tags also stop the agent from passing off a guess as a fact. A finding with
no source is a guess.

## History is not truth

Handoffs, audits and session notes are records of past work. They're useful for "why did we do this?" But their
status lines go stale the day after they're written. Make the rule explicit in `CLAUDE.md`:

> `docs/handoffs/`, `docs/sessions/` and the audit files are history, not truth. Their status lines can be out of
> date. The roadmap wins.

The flip side matters too: **check history before calling something unexpected.** Chapter 1's "unexpected tables"
were all explained in our own handoffs. Before the Brain flags something as a leftover, a mystery or an open
question, it searches the handoffs, the decision logs and the code.

## Honesty rules

Put these in `AGENTS.md`. They apply to every agent:

- Never claim a file, table, commit or result exists without having created or checked it. Give the full path of
  every file you create.
- Say which state a thing is in: **done**, **drafted (not approved)** or **proposed (not started)**.
- Don't assume when a requirement is ambiguous. Ask.

## Try it

1. Write the "which source wins" order for your project into `AGENTS.md`.
2. Add a three-line "Where we left off" box, with markers, to the top of your roadmap.
3. Go through your last ten decisions. Any that aren't in a log, write them up now.

Next: [4. The memory layer](04-memory-layer.md)
