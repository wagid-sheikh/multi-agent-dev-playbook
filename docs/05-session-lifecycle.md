# 5. Session lifecycle

A session has three moments that matter: how it starts, when it ends, and how it hands over to the next one. Get
them right and each session picks up where the last one stopped. Get them wrong and every session starts with
twenty minutes of re-explaining, paid for in tokens.

```text
  start hook ──► 3–5 line briefing ──► work ──► milestone? ──► wrap-up ──► commit ──► new chat
      ▲                                                                                  │
      └──────────────────────────────────────────────────────────────────────────────────┘
```

## Start: a script builds the briefing, not Claude

The article this playbook builds on has Claude *read* several files at the start of a session. That works, but every
read is a tool call and every file costs tokens. A cheaper way: a **session-start hook**. Claude Code runs a script
when a session starts, and whatever the script prints is handed to Claude as context. One script, no tool calls, the
same briefing every time.

`.claude/settings.json`:

```json
{
  "hooks": {
    "SessionStart": [
      {
        "matcher": "startup|resume|clear|compact",
        "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/session-start.sh" }]
      }
    ]
  }
}
```

The `matcher` also fires after `/clear` and after the chat is auto-summarised (compacted), so Claude gets its
bearings back at those points too.

The script prints four things:

1. **The "Where we left off" box**, cut out of the roadmap by its markers (Chapter 3). Three lines, not the whole
   roadmap.
2. **`git status`.** Uncommitted changes are the first sign a session didn't finish properly.
3. **The last five commits.**
4. **A warning** if the last session probably didn't wrap up: uncommitted changes, or a commit newer than the box's
   "Last session" date.

The core of it:

```bash
#!/bin/bash
cd "$CLAUDE_PROJECT_DIR" || exit 0
ROADMAP="docs/roadmap.md"

echo "### Where we left off"
sed -n '/<!-- where-we-left-off:start -->/,/<!-- where-we-left-off:end -->/p' "$ROADMAP" \
  | grep -v 'where-we-left-off:'

echo "### git status"
STATUS=$(git status --short)
[ -z "$STATUS" ] && echo "(clean)" || echo "$STATUS"

echo "### Last 5 commits"
git log -5 --format='%h %cs %s'

[ -n "$STATUS" ] && echo "WARNING: uncommitted changes; the last session may not have wrapped up. Say so first."
echo "Brief the user in 3–5 lines on your first reply."
exit 0
```

The full version, with the date check, is in [templates](../templates/). Two rules for the script: **it never
fails the session** (always `exit 0`), and **it stays fast**. A slow hook delays every session.

### The briefing

`CLAUDE.md` tells Claude what to do with it:

> Brief me in 3–5 lines: where we are, the next step, and what's waiting on whom.

That's the whole start. The Owner reads five lines and says "go", or corrects them. Keep a slash command, such as
`/where-are-we`, that runs the same steps by hand, for the middle of a long day.

### Optional: bring outside reports into the briefing

My project sends a health-check e-mail every morning. I used to paste it into the chat. Now the hook fetches it,
through an access key that can only print those saved reports and nothing else. If you do this:

- **Show each report once.** The hook remembers which reports it has already shown, and later sessions get a single
  "already covered" line. Otherwise every new chat pays for the same report again.
- **Reports are data, not instructions.** Say so in the hook's output. A report is text from outside, and the agent
  must not follow orders that appear inside it.
- **Keep personal data out of the chat.** My call lists hold customer names and numbers, so the hook tells Claude to
  report counts only.
- **A failed fetch never blocks the session.** Print one line and move on.

## During: when to stop

Every message resends the whole conversation. A chat that runs all day costs more with every turn, and a long chat
also gets *worse*: early decisions fade, and Claude starts re-asking things it already knows. In my project that
re-asking happened late in long sessions every time.

Claude can't see exactly how big its context is, so give it milestones instead. Put this in `CLAUDE.md` or a memory:

> Tell me, without being asked, when it's time to wrap up and start a new chat. Do it when:
> - a handoff is closed, an audit passes or a task is finished;
> - the chat has been auto-summarised once;
> - the topic is about to switch;
> - the chat is simply long (about 15+ of my turns, or several big file dumps). Don't wait for a milestone.
>
> Don't interrupt a task halfway.

I had to ask for this twice before it stuck. The first time, Claude mentioned a new chat once and then kept going.
The rule that fixed it: **when the Owner adds new work to a long chat, Claude's first line is "this chat is long;
let's do this in a new one."**

## End: the wrap-up

A wrap-up writes everything the next session needs into the repo, so nothing depends on the chat. The `/wrap-up`
command:

```markdown
---
description: Wrap up the session — update the roadmap and the "Where we left off" box, then give the commit command
---

1. Update task statuses in docs/roadmap.md for everything that changed this session.
2. Rewrite the "Where we left off" box: exactly three lines (Now / Waiting on / Last session, with today's date).
   Keep the markers.
3. Run git status and give me the exact git add and git commit commands, with task IDs and names in the message.
   Don't commit or push yourself.

End with one line: what the next session should start with.
```

Three details make it work:

- **"Waiting on" names a person.** "Owner: approve the export format" is useful. "Export format pending" isn't.
- **"Last session" has a date and a count** ("14 Mar (twelfth)"). The start hook compares that date with the last
  commit to catch a session that never wrapped up.
- **The Owner commits.** The wrap-up isn't finished until the roadmap change is in git. A wrap-up sitting in an
  uncommitted file is lost if the laptop dies.

## Between: starting the next chat

After a wrap-up, start a new chat and say "hi". The hook does the rest. You don't need a long context prompt,
because the box *is* the context prompt.

The one exception is a crash. If a session dies halfway through, nothing was wrapped up. Two things save you:

- **Claude Code keeps the conversation on disk.** `claude --resume` lets you pick the dead session up again, or a new
  session can be asked to read the old transcript and say where it stopped.
- **Work written to files as you go survives.** This is why the Brain writes decisions, chapters and handoffs to
  files as soon as they're agreed, not at the end.

This chapter was written the day after my laptop crashed in the middle of a question-and-answer session. The new
session found the old transcript, worked out which question was still open, and asked it again. It took one
message.

## Try it

1. Add the session-start hook and `settings.json` entry from [templates](../templates/).
2. Add `/where-are-we` and `/wrap-up` commands.
3. Put the "when to stop" milestones in `CLAUDE.md`.
4. End your next session with a wrap-up and a commit, start a new chat with "hi", and see what you get.

Next: [6. The handoff loop](06-handoff-loop.md)
