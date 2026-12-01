# 4. The memory layer

The HackerNoon article this playbook builds on solved the first problem well. It replaced one flat memory file with a
short index that points to topic files, so Claude reads what matters for today's task instead of skimming a long list.
Keep that idea. This chapter adds what a multi-agent project needs on top: **which layer each kind of instruction
belongs in, what memory is for (and isn't), and how to keep it honest over months.**

## Three layers, three audiences

| Layer | Who reads it | Where it lives | What goes in it |
|---|---|---|---|
| `AGENTS.md` | Every agent: Codex reads it automatically, and Claude and Gemini are pointed to it | In the repo, committed | Project rules every agent must follow: roles, approval gates, sources of truth, conventions |
| `CLAUDE.md` | Claude only | In the repo, committed | `@AGENTS.md` plus anything only the Brain does: session start, wrap-up, how to ask questions |
| Auto-memory | Claude only, this person only | Outside the repo (Claude Code's project memory folder) | How *this* Owner likes to work: corrections, preferences, pointers |

The test for where something goes:

- **Would another agent break the project by not knowing it?** Put it in `AGENTS.md`.
- **Is it how the Brain runs a session?** Put it in `CLAUDE.md`.
- **Is it how this Owner wants Claude to behave, learned the hard way?** Put it in memory.
- **Is it project state** (what's done, what's next)? None of these. It goes in the roadmap (Chapter 3).

That last line is the main change from the article. I started out keeping project status in memory. It went stale
quietly, and only Claude could see it: Codex never read it, and neither did I. After about two weeks I moved status into the
roadmap, which lives in the repo where everyone can read it and `git log` shows how it changed. Memory now holds
behaviour, not state.

A minimal `CLAUDE.md` in a repo where Codex also works:

```markdown
@AGENTS.md

## Start of every session
1. Read the "Where we left off" box at the top of docs/roadmap.md.
2. Run `git status` and `git log --oneline -5`. If there are uncommitted changes, say so first.
3. Brief me in 3–5 lines: where we are, the next step, who is waiting on whom.
```

The `@AGENTS.md` line imports the shared rules, so you write them once.

## MEMORY.md is a router, one line per memory

Claude Code loads `MEMORY.md` at the start of every session, and only its first part (about 200 lines when I wrote
this; check the current docs). Everything in it is paid for in every session. So it holds **one line per memory and
nothing else**:

```markdown
- [Check answers before asking](check-answers-before-asking.md) — check earlier Owner answers first; never re-ask what a general rule already settles
- [Handoff precision](handoff-precision.md) — sharp handoffs; the engineer stops and asks on ambiguity; one handoff per session
- [Trust Owner status](trust-owner-status.md) — "done/merged" means done; at most one check, reason stated first
```

The hook after the dash is what Claude uses to decide whether to open the file. Write it as the rule itself, not a
topic name. "Check earlier answers first" works. "Questions" doesn't.

## One fact per file

Each memory is a small file with a header:

```markdown
---
name: check-answers-before-asking
description: Before asking the Owner a question, check their earlier answers; never re-ask what a general rule settles
metadata:
  type: feedback
---

Before asking a numbered question, check it against the earlier answers in the Q&A record. If a general rule the
Owner gave already covers the case, apply it and say so in one line.

**Why:** twice in two days Claude re-asked points the Owner had already settled. The Owner objected both times.

**How to apply:** ask only when the record truly leaves the case open. In a long session, re-read the record first,
and suggest a new chat rather than pressing on. See [[context-hygiene]].
```

Four types cover everything:

| Type | Holds | Example |
|---|---|---|
| `user` | Who the Owner is | "Product owner; wants decisions as numbered questions with a recommendation first." |
| `feedback` | A correction or a confirmed way of working, with why | "Never re-check a status the Owner gave you more than once." |
| `project` | A goal or constraint the repo doesn't record | "The staging server is shared with another team; never restart it during their working hours." |
| `reference` | A pointer to something outside | "Production health reports arrive by e-mail at 07:30." |

`[[name]]` links tie related memories together. A link to a memory that doesn't exist yet is fine. It marks something
worth writing later.

## Feedback memories: the most valuable kind

Most of my 35 memories are `feedback`. Each one is a correction I gave once and never want to give again. The format
matters:

- **The rule** first, in one or two sentences.
- **Why:** what actually happened, with the date. Without the why, Claude applies the rule too narrowly or too
  broadly.
- **How to apply:** the concrete check to run next time.

When the same mistake happens again, **add to the existing file** ("Again 2026-03-20: …") instead of writing a new
one. A memory with three dated slips gets taken more seriously than three separate memories, and the index stays short.

Save confirmations too, not just corrections. "That handoff was exactly right; keep doing it that way" is worth
writing down. Otherwise Claude drifts away from what works.

## What never goes into memory

- **What the repo already records.** Code structure, past fixes, git history, decisions in the log, rules in
  `AGENTS.md`. A copy in memory goes stale and then contradicts the original.
- **Project status.** It belongs in the roadmap.
- **Secrets.** No passwords, tokens or keys. Key names only.
- **Raw output from tools and connectors.** Data from a database, an inbox or a tracker belongs in the answer for
  that session. At most, keep a pointer: a URL or a ticket ID.
- **One-off context.** If it only matters to today's conversation, it doesn't belong in memory.

When someone says "remember this" about something in that list, ask what was surprising about it, and save *that*.

## Keeping memory honest

Memory is written by an agent and read by an agent. Nobody notices when it rots unless you build that in:

- **Check before you save.** If a memory already covers the point, update it. Don't create a near-duplicate.
- **Delete wrong memories.** A memory that turned out false is worse than none.
- **Memories describe the past.** A memory that names a file, function or flag was true when it was written. Check
  that it still exists before acting on it.
- **Memory never outranks the sources of truth.** If a memory says one thing and the roadmap or the code says
  another, the roadmap or the code wins, and the memory gets fixed.
- **Prune when the index gets long.** Merge memories that say the same thing. Move a memory that has become a project
  rule into `AGENTS.md`, where every agent sees it, and delete the memory.

That last move is the natural life cycle. A correction starts as a memory. If it keeps coming up and applies to every
agent, it gets promoted to a written rule.

## Where's the multi-agent coordination file?

The article's `active-work.md`, a live board of what each agent is doing, is a good idea. I cover it in Chapter 10,
with the other tools for running agents in parallel. In this setup it lives in the planning repo, not in Claude's
private memory, because the Engineers need to read it too.

## Try it

1. Split your current `CLAUDE.md`: shared rules go into `AGENTS.md`, and `CLAUDE.md` starts with `@AGENTS.md`.
2. Move any project status out of memory and into your roadmap.
3. Rewrite your `MEMORY.md` as one line per memory, with the rule in the hook.
4. Next time you correct Claude, ask it to save a `feedback` memory with **Why** and **How to apply**.

Next: [5. Session lifecycle](05-session-lifecycle.md)
