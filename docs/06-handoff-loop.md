# 6. The handoff loop

This is the engine of the playbook. Every piece of code an Engineer writes goes through the same five steps:

```text
 1. Decide        2. Handoff         3. Build             4. Audit             5. Commit
 Owner + Brain ─► Brain writes  ──►  Engineer builds  ──► Brain checks the ──► Owner commits
 (numbered Q&A)   one brief file     on a fresh branch    uncommitted diff     and releases
                                     and reports            │
                                          ▲                 │ fails
                                          └─────────────────┘
```

Nothing skips a step. The Engineer doesn't start without a handoff, and nothing is committed without a passing audit.
This chapter covers steps 2 and 3. Chapter 7 covers the audit.

## The handoff is a file, not a chat message

A handoff lives in the planning repo as `docs/handoffs/H-NNN-<topic>.md`. It's numbered, committed and kept. Three
reasons:

- **The Engineer reads it from disk.** You start the Engineer with a two-line prompt that points to the file, instead of
  pasting a page of text into a terminal.
- **The audit checks against it.** The Brain needs the exact text the Engineer was given.
- **It's history.** Months later, "why does this code do that?" has an answer.

The short start prompt:

```text
Read /path/to/planning-repo/docs/handoffs/H-007-export.md. Your task is everything below the line
"Prompt for the Engineer"; the part above it is the Owner's notes. Do not edit that file. Start with its
Permission plan.
```

## Anatomy of a handoff

A handoff has two halves, split by a line.

**Above the line: the Owner's notes.** Short, and written for the Owner:

- Status, the roadmap task and the decisions that apply.
- The branch name and the commit it starts from.
- What the Owner will get, in plain words.
- **The Brain's design calls, with reasons.** These are engineering choices the Brain made, listed so the Owner can
  disagree before any code exists. This is the cheapest point to catch a wrong call.
- The release steps, for after the audit passes.
- What's *not* in this handoff, and where it went instead.

**Below the line: the prompt for the Engineer.** Every section is there for a reason:

| Section | What it does |
|---|---|
| **Read first** | `AGENTS.md`, then the environment baseline file (see below), by path |
| **Stop-and-ask rule** | Don't assume, infer or invent. If the handoff doesn't settle it, stop and ask |
| **Goal** | One or two sentences, testable |
| **Facts** | Files, line numbers and current behaviour, checked by the Brain at a named commit |
| **Changes** | Exactly what to change, file by file |
| **Must not change** | Behaviour, files and schema that must stay as they are |
| **Cases** | A table of situations and expected results (see below) |
| **Tests** | Which tests to write and which to run, by name |
| **Files in bounds** | Which files may be created or changed. Everything else is read-only |
| **Acceptance checks** | How the Engineer, and later the audit, proves it worked |
| **Report** | Write a report from the template, then stop. **Do not commit.** |

A full template is in [templates/handoffs](../templates/handoffs/).

## The stop-and-ask rule

This is the most important line in the handoff:

> Do not assume, infer or invent anything. If this handoff does not settle something, or the code differs from the
> Facts, stop and ask, then continue after the answer. Do not choose a "reasonable" option yourself.

Engineering agents are built to keep going. When something is unclear, they pick the most likely answer and carry on.
In a one-off script, that's helpful. In a project that will run for years, it's a hidden decision nobody approved.
The rule turns every gap into a question, and every question shows the Brain where the handoff was weak.

## The cases table

For any rule, guard or calculation, the handoff lists cases:

| # | Situation (before → action) | Expected |
|---|---|---|
| C1 | No payment yet → full payment arrives | Order marked paid |
| C2 | Part paid → second payment completes it | Order marked paid, one receipt per payment |
| C3 | Paid → refund arrives | Order reopened, refund shown |
| C4 | Exactly at the limit | Accepted |
| C5 | One unit over the limit | Refused, with the message "…" |

Cover every way the data can change (add, change, remove, and change while something else is in progress), every
path that writes it (the batch job, the API, a script), and the boundaries (exactly at a limit, one step either
side). **Every row becomes a test.** The table does double duty: it forces the Brain to think the rule through
before handing it over, and it gives the audit a checklist.

## The environment baseline: write once, point to it

Some rules apply to every handoff: the language version, the code style, how to run tests, what never to touch, the
permission plan. Don't paste them into each handoff. Keep them in one file, `docs/handoffs/_environment-baseline.md`,
and have every handoff say:

> Read `docs/handoffs/_environment-baseline.md` in full: it is part of this handoff. Follow it strictly; where it and
> this handoff differ, this handoff wins. Confirm in your permission plan that you have read it.

That saves tokens on every handoff, and a fix to the baseline reaches every future handoff at once. Mine holds:

- **Environment:** language and tool versions, how the dev database is reached, which folders are scratch.
- **Code quality standard:** for code you'll maintain for years: descriptive names, type hints, docstrings,
  comments that explain *why*, no magic numbers, short functions. Readability beats brevity.
- **Test rules learned the hard way:** never call a tool from a test unless the project installs it, and never let a
  result depend on the time of day or the machine's time zone.
- **The permission plan** (next section).

## The permission plan: one approval, then straight through

The Engineer's first step, before it changes anything:

1. **Read the whole handoff and every file it names.** Work out every permission the task will need, from start to
   cleanup.
2. **Conflict sweep.** For every function the handoff changes, find every caller and every test or report that reads
   its output. Trace each case through today's code. Collect every gap or conflict, each with a recommended answer.
3. **Send one numbered list:** each permission (the exact command, what it touches, why, and what gets cleaned up),
   plus every question from the sweep. "None" for any category it doesn't need.
4. **Wait for approval.** It covers only the listed items, exactly as written. It's never a blanket approval.
5. **Then go straight through to the report.** If something new comes up, stop, collect everything still missing,
   and ask once.

Before this, I was approving something every five to ten minutes. After it, a typical handoff needs one approval at
the start. Chapter 8 shows the other half: a wrapper script that makes the common commands safe to pre-approve, so
most of the list is "covered by the standing rule".

The conflict sweep was added after one handoff needed five answers from me mid-build. Each answer meant the Engineer
stopped, I switched context, and the whole session waited. Collecting the questions up front turned five interruptions
into one.

## The report: short, with evidence

The Engineer finishes by writing a report from a template, with a length limit (mine is 60 lines):

- Branch and base commit. **"Nothing committed."**
- Files changed, one line each.
- Each acceptance check: Pass or Fail, with the log path as evidence.
- Where the code standard couldn't be met, and why.
- Questions asked and the answers given.
- **Assumptions made.** The expected answer is "none".
- What wasn't done, and why.

The length limit matters. An Engineer left to itself writes a long story of everything it did, and the Brain then
pays to read it during the audit.

## The Brain's self-check before handing over

Most mid-build questions are the handoff's fault, not the Engineer's. After a run of handoffs that each needed several
answers from me, I asked Claude why it kept doing half a job. The fix is a required self-check before any handoff goes
out:

- **Open every file the change touches**, templates included. Don't write from memory.
- **Trace each new rule against today's code** for the same input. A new rule that raises a warning the main branch
  doesn't will surface mid-build.
- **Write promises as general rules**, such as "no new warnings for any input that passes today", not as a list of
  cases. Lists miss cases.
- **Find every test that touches the change.** Search for every test that calls a changed function or renders a
  changed template, and put those files in the test list.
- **List the repo-wide guard tests** the change could trip: tests that forbid new environment variable reads, check
  the set of database tables after a migration, require unique test file names, and so on. A change that trips one
  only shows up in the slow full-suite run at commit time.

That last point cost me most. Each failed full-suite run at commit was about twenty minutes of my time, and it was
always a guard test the handoff hadn't mentioned.

## One handoff per session

Write one handoff per Brain session, then wrap up. A handoff needs the Brain's full attention on one piece of code.
Writing three in a row in one long chat gives you three handoffs that are each a little worse, and a context full of
the wrong files.

## Letting the Brain drive the Engineer

Chapter 2 described the standing rule that lets Claude run the Engineer once the Owner says "start H-NNN". The
mechanics:

- **Run the Engineer without a screen.** Most engineering CLIs have a non-interactive mode that writes its events and
  final message to files and can resume the same session with new text. The [adapters](../adapters/) give the
  commands for each tool.
- **Claude answers the permission plan and engineering questions** within the rule's limits, and stops for the Owner
  on anything in the reserved list.
- **Every answer is logged** in a "rounds" section of the handoff: the item, Claude's answer, its source and its
  class.
- **Audit loop.** On a failed audit, Claude resumes the same Engineer session with the findings and audits again. At
  most three audits; a third failure stops for the Owner.
- **On a pass, Claude stops** and gives the Owner the commit command. The passing audit lists every answer Claude
  gave, so the Owner can overrule any of them before committing.
- **Visibility.** At every round Claude posts two or three lines in the chat, and the Owner can say "stop" at any
  time.

## Try it

1. Copy the handoff template and the environment baseline from [templates/handoffs](../templates/handoffs/).
2. Write your next piece of Engineer work as a handoff file, with a cases table.
3. Start the Engineer with the two-line pointer prompt and ask for a permission plan first.
4. Count the times you were interrupted. Then compare with your last handoff written in chat.

Next: [7. Audits](07-audits.md)
