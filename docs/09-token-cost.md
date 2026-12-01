# 9. Token cost

Most of the savings in this playbook come for free from the earlier chapters. A session that starts from a five-line
briefing, a handoff that doesn't need three rounds of questions, an audit that passes the first time: each of those
is also fewer tokens. This chapter collects the cost levers in one place: first for a subscription, where the limit
is your plan's usage cap, then for the API, where you pay per token.

Product details change often. Everything about Claude Code and the API below was checked against the official docs
in December 2026. Check them again before you rely on a number.

## Where tokens actually go

Two facts explain most of the bill:

- **Every message resends the conversation.** Turn 40 of a chat pays for turns 1 to 39 again. Prompt caching makes
  the repeat cheaper, but not free, and a long chat still costs more per turn than a short one.
- **Everything Claude reads stays in the conversation.** A 600-line test log read once is paid for on every later
  turn of that chat.

So the expensive habits are long chats, big reads, and work done twice. In my project the worst offenders were:

| Habit | What it looked like | The fix |
|---|---|---|
| Long chats | One chat all day, across several topics | Milestones and a wrap-up (Chapter 5) |
| Re-checking settled facts | I said "merged"; Claude ran several GitHub checks anyway | Trust the Owner's status; one check at most, with the reason stated first |
| Drip-feeding | One read-only command per message | One script that collects everything at once |
| Re-deciding | A question with no recorded answer, debated again next week | Decision logs (Chapter 3) |
| Reading long output | Full test logs pulled into the Brain's context | Short summaries, full log on disk (below) |
| Full test runs by the Engineer | The whole suite on every handoff | The Engineer runs its own tests; the commit script runs the full suite once |

## Subscription: keep the context small

On a subscription you don't see a bill, but every one of these habits eats into the usage limit.

- **Start new chats often.** `/clear` costs nothing. Use the milestones from Chapter 5: a handoff closed, an audit
  passed, a topic switch, or simply a long chat. The wrap-up writes everything the next chat needs into the repo
  first.
- **Wrap up before a long break.** Claude Code caches the conversation automatically, but the cache expires. The docs
  say your first message after a break longer than the cache lifetime "misses the cache and reprocesses your full
  context". Coming back to a long chat after lunch is the most expensive message of the day. A fresh chat with a
  five-line briefing is cheaper.
- **Compacting isn't free.** `/compact` reads the whole conversation to summarise it. If the work has reached a
  natural stop, a wrap-up and `/clear` is cheaper and loses less.
- **Keep the always-loaded files short.** `CLAUDE.md` and everything it imports load in every session; the docs
  suggest keeping `CLAUDE.md` under 200 lines. Claude Code loads the first 200 lines or 25 KB of `MEMORY.md`. That's
  why it's a one-line-per-memory index (Chapter 4). Move rare instructions into the files they belong to, such as
  the environment baseline or a skill, which are read only when needed.
- **Point to files, don't paste them.** The handoff is read from disk with a two-line start prompt. The environment
  baseline is referenced by path, not copied into each handoff (Chapter 6).
- **Turn off what you don't use.** Run `/context` to see what fills the context, and `/mcp` to disable unused MCP
  servers. A command-line tool such as `gh` often does the same job for less.

## Subscription: model and effort per task

Not every task needs the strongest model at full effort.

- `/model` switches the model during a session; `/effort` sets how hard it thinks (`low` to `max`). The docs suggest
  the stronger, more expensive model for "complex architectural decisions or multi-step reasoning" and the cheaper
  one for most coding.
- **Planning, debate and audits** are where judgement matters. That's the Brain's job, and I keep it on the strongest
  model.
- **Mechanical work**, such as updating a status table, running a wrap-up or renaming across files, does fine at
  lower effort or on a cheaper model.
- **Subagents** can have their own model. A read-only search or a log summary can run on the smallest model, and its
  long output stays out of the Brain's context: only the summary comes back.

## Subscription: offload building to the Engineer

Building is the token-heavy part: many file reads, many edits, many test runs. Putting it on the Engineer (Chapter 2)
does three things for cost:

- **The Brain's context stays small.** It sees the handoff, the report and the diff, not every file the Engineer
  opened along the way.
- **The work runs on a different plan.** If the Engineer is another vendor's tool on its own subscription, its tokens
  don't count against your Claude limit at all.
- **The report has a length limit.** Sixty lines, from a template. Without a limit the Engineer writes a long story,
  and the Brain pays to read it during the audit.

Make the Engineer token-sparing too. My wrapper script (Chapter 8) writes the full output of every test run to a log
file and shows only the last few lines, or the failures. The Engineer runs only the tests for what it built, plus the
lint checks. The full suite runs once, in the commit script, on the exact code that was audited. Do the same for
the Brain: run tests through a script that saves the full log and prints only the summary.

## Subscription: briefings from hooks, not from re-reading

A session-start hook (Chapter 5) prints the "Where we left off" box, `git status` and the last commits. Claude gets
its bearings with no tool calls and no file reads. Outside reports, such as a morning health e-mail, come in the same
way, and the hook shows each report only once. Later sessions get one line saying it was already covered, instead of
paying for the same report again.

## API: the per-token levers

If you run agents through the API, you pay for every token, and four levers matter most. The prices below are the
published list prices at the time of writing; check the current pricing page.

**Prompt caching.** The API can cache the start of a request (the system prompt, tool definitions, the early
conversation) and reuse it on the next request. Cache reads are billed at a fraction of the normal input price: about
a tenth on most models, less on some newer ones. Writing to the cache costs a little more than a normal input token
(1.25 times for the default 5-minute lifetime, 2 times for 1 hour). So caching pays off from the second request that
reuses the same prefix. The cache matches by prefix, so any change near the start, such as a timestamp in the system
prompt, makes everything after it a miss. Put the stable parts first and the changing parts last.

**Batch processing.** Work nobody is waiting for, such as evaluation runs, backfills or nightly reports, can go
through the Message Batches API at half price. Results arrive within 24 hours. The discount stacks with caching.

**Model routing.** The same family spans a wide price range. At the time of writing, per million input and output
tokens: the top model $8 / $40, Opus $4 / $20, Sonnet $2 / $10, Haiku $0.10 / $0.50. Before building a cascade of
models, try the stronger model at lower effort on the same task. It's often as good, and one model means one cache.

**Effort and budgets.** The effort setting trades thoroughness for tokens within one model. Use high effort for hard
reasoning and low for simple, high-volume steps. Judge cost per finished task, not per request: a cheap request that
needs three retries isn't cheap.

## Measuring it

You can't manage what you don't look at, but don't over-engineer it.

- **In Claude Code, `/usage`** shows plan usage bars and a breakdown for subscribers, and an estimated cost for API
  users. Look at it at the end of a heavy day, not every hour.
- **Count the waste, not the tokens.** The cheapest signals are in your own records: how many questions a handoff
  needed mid-build, how many audit rounds, how often Claude re-asked something already decided. Each one is a session
  you paid for twice.
- **Save each lesson once.** When you catch a costly habit, save it as a feedback memory with the reason (Chapter 4),
  so it doesn't come back next month.

## Try it

1. Run `/context` in your next session and see what's taking up space before you've typed anything.
2. Check how long your `CLAUDE.md` and `MEMORY.md` are. Cut both to what every session needs.
3. Make your test commands print a summary and save the full log to a file.
4. Start a new chat at the next milestone, even if the current one feels fine.

Next: [10. Many repos, parallel agents](10-many-repos-parallel-agents.md)
