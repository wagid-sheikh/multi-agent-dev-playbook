# 11. Field notes

These are notes from running this setup on real projects: a CRM with a frontend, an API and an ETL job, and a smaller
point-of-sale project. Nothing here is theory. Every rule started as something that went wrong.

## What the setup looks like in practice

A normal day on the CRM:

1. **I open a new chat and say "hi".** The start hook prints the "Where we left off" box, `git status`, the last five
   commits and the server's morning report. Claude briefs me in five lines.
2. **We decide.** Claude brings numbered questions, each with options and a recommendation. I answer with a number
   and a letter, such as "Q12 A". Claude records the decision.
3. **Claude writes the handoff** and runs its self-check. I read the Owner's notes at the top, mainly the design calls,
   and say "start".
4. **Claude runs the Engineer** without a screen, answers its permission plan and engineering questions within the
   standing rule, and audits the result. A business question stops for me.
5. **On a pass, I run one command.** The commit script checks the audit's tree id, runs the full suite, commits, and
   releases through the dev server to production.
6. **Wrap-up.** Claude updates the roadmap and the box, and I commit it. Next chat.

My part is decisions, approvals and one command per release. That was the goal from Chapter 1.

## Mistakes that became rules

| What happened | The rule it became |
|---|---|
| Claude called some tables an "unexpected finding" and proposed dropping others that an approved decision kept on purpose | Before calling anything unexpected, search the handoffs, decision logs and code for it |
| Claude re-asked business questions I had already answered | Check earlier answers before asking; if a general rule settles it, apply it and say so in one line |
| A handoff passed its audit, then broke production, because its tests used fakes of an external web page | Changes that depend on a live external system get a live proof run with a pass bar (for example, 20 runs in a row) before release |
| A fix for under 1% of cases was about to change the code path that works for the other 99% | Rare-case fixes reuse the working path up to the data fetch, then run as a separate step with the smallest possible writes |
| Project status in Claude's memory went stale, and only Claude could see it | Status lives in the roadmap; memory holds behaviour |
| I said "merged"; Claude spent several checks confirming it | The Owner's status is a fact; at most one check, with the reason stated first |
| I had to point out missing linting and thin logs | The Brain acts as the expert: it chooses standard engineering practice itself and asks only business questions |
| My normal SSH key worked from Claude's shell | A deny list for the Brain, and Owner-run checks for production |
| Tests that passed for the Engineer failed at commit: a tool only the agent had, a clock-dependent test | Both checks are in the environment baseline and the audit |
| An audit without its `Result` line stopped the commit | Every audit copies the header of the last passing one |
| Handoffs left gaps the Engineer had to ask about mid-build | The Brain's self-check before any handoff goes out |

The pattern behind most of these: **the agent had the information and didn't look.** The fix is rarely a smarter
agent. It's a rule that says where to look, written where the agent will read it.

## Numbers

From the CRM project, over about six weeks:

- About **fifty** handoffs and fifty planning sessions.
- **13 of 42** audited handoffs needed a second audit round. Each of those would otherwise have been a commit with
  something wrong in it.
- In the trial of Claude driving the Engineer, Claude answered **38 of 41** permission items. Four questions stopped
  for me, and one of those should have been Claude's to answer.
- A failed commit run cost me about **twenty minutes**. That one number drove most of the test rules in Chapters 6
  and 7.

## What I'd do on day one next time

1. **Create the planning repo first,** with `AGENTS.md`, `CLAUDE.md` (one line: `@AGENTS.md`), a roadmap with a
   "Where we left off" box, and a decision log in each repo.
2. **Add the start hook and `/wrap-up` on the first day.** They cost an hour, and they turn every later session from
   a restart into a resume.
3. **Write the approval gates and the deny list** before the first agent runs a command.
4. **Write handoffs as files from the first piece of work,** with a cases table and the stop-and-ask rule.
5. **Build the wrapper script the first time the Engineer asks to run tests.** Allow it by absolute path.
6. **Audit to a file with a `Result` and `Tree` line,** and have the commit script check them.
7. **Save every correction as a feedback memory** with the reason. Promote it to `AGENTS.md` when it applies to every
   agent.
8. **Start new chats early.** Nothing else on this list saves as much for as little effort.

Start with the [templates](../templates/), and change them as your own mistakes teach you.

Back to the [README](../README.md)
