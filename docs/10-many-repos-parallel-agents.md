# 10. Many repos, parallel agents

Everything so far works for one project with one Engineer at a time. This chapter is about more: several repos,
several projects, and agents building at the same time. The loop doesn't change. What changes is that agents can now
collide: two branches in one folder, two migrations with the same number, two Brains making decisions about the same
thing.

## One planning home per project family

A **project family** is the set of repos that ship one product: say, a frontend, a backend and an ETL job that feeds
them. Give each family one planning repo and one Brain (Chapter 2). All debate for that family happens there, and each
decision is recorded once, in the repo it affects.

Separate products get separate homes, even when one person owns both. I run two: the CRM family from Chapter 1, and a
small point-of-sale project with its own planning repo, its own Brain and its own decision numbers. They share a
server, and once they shared a job: the CRM's nightly backup had to carry the other project's database too.

That's where a second Brain earns its keep, and where the rules matter most:

- **Each Brain decides only for its own family.** The CRM side wrote what it needed from the other project, in
  writing: the file names, the checks, the timing.
- **The work ran under the owning project's rules.** The other project's Brain wrote its own handoff, its Engineer
  built it, and its Brain audited it.
- **The requesting Brain reviewed only its contract.** It read the other project's audit and the parts of the diff
  that touched the agreement, and wrote one line per contract item: met or not.
- **The Owner carried the messages** and merged. Neither Brain wrote in the other's repo.

It took a few relays. But no Brain made a decision it didn't own, and both logs say what was agreed.

## Branches and worktrees

One rule prevents most collisions: **one agent per checkout.** A folder can hold only one branch, so two agents in
one folder will sooner or later switch the branch under each other.

- **One branch per handoff,** cut from the latest `main`, named after it: `feature/H-NNN-export`.
- **One worktree per branch.** `git worktree add` gives each branch its own folder from the same repository. The
  Engineer works there; the main folder stays on `main` for the Brain to read. Claude Code can start a session in a
  new worktree directly (`claude --worktree <name>`), and a subagent can be given its own worktree.
- **One environment per worktree.** If the app needs a database or a local site, each worktree gets its own copy, set
  up by one command. Two Engineers sharing a test database will break each other's tests.
- **Scripts create and remove worktrees.** In my second project, `flow.sh start H-NNN` creates the branch and the
  worktree, and `flow.sh finish H-NNN` commits, merges, removes the worktree and refuses unless the latest audit
  passed. Nobody types worktree commands by hand, so none are left behind.

The CRM project doesn't use worktrees, because it runs one Engineer at a time and that has been enough. Start with
branches. Add worktrees the day a second agent needs to build while the first is still working.

## Ownership for shared files

Some files can't be split: database migrations, shared models, configuration. Two agents editing them at once give you
a merge conflict at best and two migrations with the same number at worst. The rule from Chapter 2:

- Shared areas need a decision before anyone changes them.
- Only one agent works on a shared area at a time.
- Each Engineer has its own area: these folders, these tests.

The handoff's "Files in bounds" list (Chapter 6) is what enforces this. Two handoffs whose bounds overlap don't run at
the same time.

## A live board for parallel agents

The baseline article suggests an `active-work.md`: one file that says what each agent is working on right now. I
haven't needed one yet, because with one Engineer per repo the roadmap and the branch list say enough. When you run
agents in parallel, this is the form I'd use:

```markdown
# Active work (updated by the Brain when an Engineer starts or finishes)

| Agent | Handoff | Branch / worktree | Areas claimed | Started | Status |
|---|---|---|---|---|---|
| Codex | H-031 export | feature/H-031-export | api/export/, tests/api/test_export.py | 14 Mar | Building |
| Claude (2nd session) | H-032 receipts | feature/H-032-receipts | templates/receipt*, migrations/ | 14 Mar | Audit round 1 |
```

- **It lives in the planning repo,** not in Claude's private memory, so every agent and the Owner can read it.
- **Claim before you start, clear when merged.** A claimed area isn't touched by anyone else. A row with no update for
  a day is a question for the Owner.
- **It isn't the roadmap.** The board is about the next few hours; the roadmap is about the project. Keep both.

## Who writes, who audits

With more agents it's easy to lose track of who wrote what. Keep one rule: **whoever writes a change can't audit
it.** Fixes after an audit go back to the Engineer that built the handoff, in its worktree. If the Owner asks another
agent to make a fix, that agent is now the writer, and the re-audit goes to one that didn't write it. My second
project's finish script checks this from a line at the top of each fix round in the report.

## One handoff per session

Chapter 6 says one handoff per Brain session. With parallel Engineers this matters more, not less. Run one Brain
session per handoff in flight, each starting from the same briefing. A single Brain session juggling three Engineers
fills its context with three sets of files and gives each one a third of its attention.

## Cross-project memory without leaks

Claude Code keeps auto-memory per project folder. That's mostly what you want: one project's customers, servers and
decisions stay with that project. A few points to watch:

- **Personal preferences can travel.** How you like questions asked, or that you want a recommendation first, goes in
  your user-level `~/.claude/CLAUDE.md`, which every project loads.
- **Project facts never travel.** Customer names, store codes, server details and decision numbers stay in their
  project. If another project needs a fact, the Owner passes it on, or the Brain reads the other repo, read-only, and
  cites it.
- **Lessons travel as rules, not as memories.** When a lesson from one project applies everywhere, write it as a
  general rule in a shared place, such as your own playbook or a template, and drop the project details. That's how
  this playbook was written.
- **Worktrees share one memory.** Claude Code keeps one memory folder per repository, shared across its worktrees.
  Parallel sessions in different worktrees all write to the same memory, so let only the main Brain session save
  memories.

## Try it

1. Write down your project families and the planning repo for each.
2. List the shared files in each repo, and who owns changes to them.
3. Next time two agents need to build at once, give each its own worktree and environment, and start an
   `active-work.md` board.
4. Move any personal preference that's copied across projects into your user-level `CLAUDE.md`.

Next: [11. Field notes](11-field-notes.md)
