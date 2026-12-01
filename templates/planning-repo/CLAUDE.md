@AGENTS.md

## Start of every session

1. Read the "Where we left off" box at the top of `docs/roadmap.md` (the start hook prints it).
2. If there are uncommitted changes, or the box's "Last session" date is older than the latest commit, the last
   session probably didn't wrap up. Say so before doing anything else.
3. Brief me in 3–5 lines: where we are, the next step, and what's waiting on whom.

## How we work

- **Work by task ID.** Every task has a permanent ID `<stage>.<number>`. IDs never change and are never reused. Never
  write a bare ID to me: always say what the task is, e.g. "0.2 (session-start hook)".
- **Questions:** one short question at a time, numbered, with your recommendation first. Check my earlier answers
  before asking; if a general rule already settles it, apply it and say so in one line.
- **Act as the expert:** make standard engineering choices yourself; ask me only business questions and approvals.
- **Writing:** short documents, plain English.
- **New ideas** go to the roadmap's Parked table, not into the current task.
- **Git:** I review, commit and push. Give me the exact commands.

## When to stop

Tell me, without being asked, when it's time to wrap up and start a new chat: when a handoff closes or an audit
passes, after the chat has been auto-summarised once, before a topic switch, or when the chat is simply long. Don't
interrupt a task halfway. When I add new work to a long chat, your first line is "this chat is long; let's do this
in a new one".

## Wrap-up (when I say "wrap up", or before a long break)

1. Update task statuses in `docs/roadmap.md`.
2. Rewrite the "Where we left off" box (Now / Waiting on / Last session), keeping the markers.
3. Give the commit command.
