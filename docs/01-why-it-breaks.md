# 1. Why long multi-agent projects break

I run a long project with two code repos: a CRM with a web frontend, and an ETL-and-API backend that feeds it. Claude
plans with me, and an engineering agent (mostly Codex) writes most of the backend code. Over about five weeks that came
to roughly fifty handoffs and fifty planning sessions. I'm now bringing the same setup to a mobile scanning app and a few company
websites.

The first weeks were slow, frustrating and expensive. Here is what went wrong. Every rule in this playbook started as
one of these problems.

## Every session starts from zero

Each new Claude session knew nothing about yesterday. I re-explained which branch was live, what we had decided and
what was waiting on me. When I didn't, Claude asked again. Twice in two days it re-asked a business question I had
already settled. Both times I had to dig up my earlier answer and paste it back in.

Claude Code's built-in memory helped, but a single memory file is a junk drawer. Facts about deployment, coding style
and one customer's edge case all sat in one list. Whatever mattered today was buried somewhere in the middle.

## Agents that can't see each other's rules

The backend repo had an `AGENTS.md`, which Codex reads automatically, but no `CLAUDE.md`. When Claude worked there, it
worked without the rules Codex followed. Decisions were the same story. Each repo kept its own log, and a decision
copied into both soon said two different things.

Nothing stopped two agents from editing the same file or creating two database migrations with the same number.

## I became the relay

The engineering agent asked for permission every five to ten minutes. Each time, I had to work out whether "run this
command" was safe on my own machine. I wasn't going to give it blanket approval and risk my Mac.

Then came the questions. Codex asked, I copied the question to Claude, and I copied the answer back. Over about forty
handoffs I noticed that almost all of those questions were engineering calls Claude would have made anyway. One typical
handoff had seven permission items: six were engineering, one was a real business question. I was a human clipboard.

## Half-finished handoffs make the engineer guess

When a handoff left a gap, the engineer had two bad choices: guess, or stop and wait for me. One handoff needed three
answers from me mid-build. Every gap was in the handoff itself: a new rule that set off a warning the main branch
didn't, and a reference to a report section that had been removed weeks earlier. I asked Claude why it kept doing
half a job.

## The brain hallucinates when it doesn't check history

Once, while taking stock of a database, Claude called some tables an "unexpected finding". It proposed dropping others
that an approved decision kept on purpose. It also asked who owned tables the ETL had been using for weeks. All of the
answers were already in our own handoffs and decision logs. It just hadn't looked. I ended that session.

## Token burn

Several habits used up my plan limits without moving the project forward:

- **Long chats.** Every message resends the whole conversation, so a chat that runs all day gets more expensive with
  every turn.
- **Re-checking settled facts.** I said "PR done and merged". Claude then ran several GitHub checks to confirm it anyway.
- **Drip-feeding.** Claude sent one read-only command per message for facts a single script could have collected at
  once.
- **Re-deciding.** A question without a recorded answer gets debated again in the next session, and paid for again.

## Expensive failures at the end of the line

My commit script runs the full test suite before it commits. A failed run costs me about twenty minutes. One handoff
failed twice. One test called a search tool that exists only inside agent sessions. Another was an old clock test that
failed only overnight. I commit at night.

## What I wanted instead

- **A session that resumes, not restarts.** It starts with a three-line briefing built by a script, not from
  re-reading everything.
- **One place for each kind of truth,** and a rule for which one wins when two disagree.
- **A brain and hands.** Claude plans, writes precise handoffs and audits. Engineers build exactly what the handoff
  says, and stop to ask instead of guessing.
- **Permissions decided once, up front,** so engineers run straight through without prompting me.
- **Me only for decisions, approvals and commits.** No more relaying.
- **Lower token use as a side effect** of all of the above, not as a separate effort.

The HackerNoon article "How I Built a Persistent Memory System for Claude Code" covers the first point well: a routing
index and topic files instead of one flat memory. This playbook starts there and adds the rest. That means roles,
handoffs, audits, permissions, and cost discipline for a project where several different agents work for months.

Next: [2. Roles: Owner, Brain, Engineers](02-roles.md)
