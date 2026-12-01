# 2. Roles: Owner, Brain, Engineers

Most of the problems in Chapter 1 come from one cause: nobody knew who was supposed to do what. Claude coded when it
should have planned. Codex made product calls when it should have asked. I relayed messages when I should have been
deciding. This chapter gives each role a clear job and clear limits.

## The three roles

| Role | Who | Does | Never does |
|---|---|---|---|
| **Owner** | You | Decides business questions, approves, commits, releases, touches production | Relays messages, makes routine engineering calls |
| **Brain** | Claude, in the planning repo | Debates options, records decisions, writes handoffs, audits the result, keeps the plan and memory current | Edits the code repos, commits, touches production |
| **Engineer** | Codex, Gemini, or a second Claude session | Builds exactly what the handoff says, runs its own tests, reports what changed | Decides scope or business rules, guesses at gaps, commits |

One person can hold more than one role on a small project. Keep the hats separate anyway. When Claude is about to edit
backend code, ask: "Is this the Brain or the Engineer talking?" If it's the Brain, write a handoff instead.

## The Owner: decisions, approvals, commits

The Owner's time is the scarcest resource in the project, so it goes only where nobody else can stand in:

- **Business decisions.** Money, customers, staff, what a report or e-mail says, scope, thresholds.
- **Approvals.** Database writes, new dependencies, deleting files, anything outward-facing.
- **Commits and releases.** The Owner commits after the audit passes. The agents never do.
- **Production.** Agents get no production credentials. The Owner runs read-only check scripts and pastes the output back.

Everything else, the Owner delegates. If you're answering "which test file?" or "may I run the test suite?", the
system is leaking work to you. Chapter 8 fixes the permission side and Chapter 6 fixes the questions.

## The Brain: plan, write down, audit

Claude is the Brain because it does the work where memory and judgement matter most:

- **Debate.** Every decision comes as a numbered question with options and a recommendation. The Owner picks one,
  and the Brain records it.
- **Write it down.** The Brain keeps the roadmap, the decision logs and the memory files current. A decision that
  isn't written down gets debated again next session, and paid for again.
- **Handoffs.** The Brain turns a decision into a self-contained brief: the goal, the decisions that apply, which
  files are in and out of bounds, the acceptance checks, and "do not commit".
- **Audits.** When the Engineer reports back, the Brain checks the uncommitted changes against the handoff, read-only.
  Nothing gets committed until the audit passes.
- **Acts as the expert.** The Brain makes standard engineering choices itself and asks the Owner only business
  questions. "Should the test use a fixture or a factory?" is not an Owner question.

The Brain works from a planning repo (see below). It reads the code repos but doesn't edit them.

## The Engineer: build to the brief

The Engineer is the hands. It gets a handoff, a branch and a fixed set of permissions, and it works through to a final
report:

- It builds only what the handoff says, inside the files the handoff allows.
- It runs its own tests and the project's quality gate before it reports.
- **When something is ambiguous, it stops and asks. It doesn't guess.** A guess in code is a hidden decision, and a
  hidden decision is what the audit exists to catch.
- It reports what changed, what it tested and what it couldn't do. It doesn't commit.

Which tool plays the Engineer doesn't matter much. The method is the same for Codex, Gemini or a second Claude
session. The [adapters](../adapters/) cover the differences: each tool's instruction file, its sandbox and how you run
it without a screen.

## Why the Brain doesn't build and the Engineer doesn't decide

It looks wasteful to split the work. Claude can write code, so why hand it to another agent? I've found three reasons:

1. **The audit is only independent if someone else wrote the code.** An agent checking its own work finds what it
   meant to do, not what it did.
2. **Cheaper tokens for bulk work.** Planning needs long context and judgement. Building needs many tool calls over
   files. Putting the building on a separate agent, often on a separate plan, keeps the Brain's context small and its
   limits for thinking.
3. **Decisions stay visible.** If the Engineer may not decide, every decision passes through the Brain and lands in a
   log. If it may, the decisions end up buried in a diff.

## Letting the Brain drive the Engineer

At first I started every Engineer run myself. I carried its questions to Claude and the answers back. After about forty
handoffs I noticed that nearly all of those questions were engineering calls. So I approved a **standing rule**: once I
say "start" on a handoff, Claude runs the Engineer itself and answers its questions, within tight limits:

- **Claude may approve** only commands in the project's safe wrapper, edits to files the handoff allows, and reading
  the repo.
- **Claude may answer** only engineering questions that follow from the handoff, an approved decision or the code,
  and it names the source.
- **These always stop for me:** money, customers, staff, what a report says, schema changes, business rules,
  scope, production and secrets. When it's unclear which kind of question it is, it's mine.
- **Claude never** edits the code repo itself, commits, or widens the Engineer's sandbox.
- **Every answer is logged** in the handoff, and the passing audit lists them, so I check them before I commit.

That removed me as the relay without removing me as the decision-maker. Chapter 6 shows the full loop.

## Repo split: one planning repo, many code repos

Give the Brain a home of its own:

| Repo | Holds | Never holds |
|---|---|---|
| **Planning repo** (often the frontend, or a plain `planning` repo) | Scope, roadmap, all discussion, cross-repo decisions, handoffs, audits | Code for other repos |
| **Each code repo** | Code, migrations, tests, its own decision log, its own `AGENTS.md` and `CLAUDE.md` | Debate |

Three rules keep this clean:

- **All debate happens in the planning repo.** The result is recorded once, in the log of the repo it affects. A
  decision that touches both is written in full in one log and referenced by ID in the other. If you copy a decision
  into both, the copies drift.
- **Every agent that works in a repo finds its rules there.** If Codex reads `AGENTS.md` and Claude reads
  `CLAUDE.md`, the repo needs both. The simplest version is a `CLAUDE.md` with one line, `@AGENTS.md`.
- **Ownership for shared areas.** If two Engineers work in one repo, give each one an area. Shared files such as
  migrations, models and config need a decision first, and only one agent works on them at a time. Each task gets its
  own branch or worktree.

## Try it

1. Write down the three roles for your project, with names, in your planning repo's `AGENTS.md`.
2. List five things you did for your agents last week. For each one, decide which role should have done it.
3. Add the "stops for the Owner" list to your Engineer's instruction file.

Next: [3. Sources of truth](03-sources-of-truth.md)
