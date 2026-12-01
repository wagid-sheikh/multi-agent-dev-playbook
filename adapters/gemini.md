# Adapter: Gemini CLI as Engineer

> **Unproven.** I haven't run this playbook with Gemini CLI as the Engineer. This page maps the method onto Gemini
> CLI's documented features, checked against its official docs (geminicli.com/docs) in December 2026. Test each step
> before you rely on it, and please send corrections.
>
> **Check which CLI you have.** At the time of writing, the docs say Gemini CLI was replaced by Antigravity CLI for
> unpaid and Google One users, and point users of the newest Gemini model to Antigravity. If that's you, the ideas
> below still apply, but the names and settings may differ.

## Instruction file: GEMINI.md or AGENTS.md

Gemini CLI reads context files named `GEMINI.md` by default: a global one in `~/.gemini/`, then files in the
workspace and its parent folders, then files in folders as tools touch them. All of them are joined and sent with
every prompt.

To have it read the same `AGENTS.md` as your other agents, set the file name in `.gemini/settings.json`:

```json
{ "context": { "fileName": ["AGENTS.md", "GEMINI.md"] } }
```

`/memory show` prints what was loaded. Check it once: the Engineer must see the approval gates and the stop-and-ask
rule.

If you turn on trusted folders, an untrusted folder loads no context files, ignores project settings and won't
auto-approve tools. Trust the repo folder before the first run.

## Sandbox and approval modes

- **Sandbox:** `gemini -s` (or `--sandbox`), or `"tools": { "sandbox": true }` in settings. On macOS the default
  profile confines writes to the project folder and allows broad reads and network access. Other profiles are
  stricter, and Docker or Podman containers are also supported.
- **Approval mode:** `--approval-mode default` asks before shell commands and file writes; `auto_edit` approves file
  edits only. **Don't use `yolo`** (or `--yolo`): it approves everything, which is the opposite of this playbook.

The Engineer should run sandboxed, with file edits auto-approved (`auto_edit`) and shell commands allowed only
through the wrapper.

## Allow-listing the wrapper

Gemini CLI's policy engine reads TOML rules. Rules in the user folder (`~/.gemini/policies/*.toml`) work; the docs
say project-level policy folders currently have no effect. A rule for the wrapper:

```toml
# ~/.gemini/policies/agent-check.toml
[[rule]]
toolName = "run_shell_command"
commandPrefix = "/Users/you/.local/bin/agent-check"
decision = "allow"
priority = 100
```

Notes from the docs:

- **A prefix covers every subcommand.** Unlike the Codex rule, `commandPrefix` doesn't list subcommands. That's
  acceptable only because the wrapper refuses anything it doesn't know. For a tighter rule, use `commandRegex`
  instead (you can't use both in one rule).
- **Redirection still asks.** By default the policy engine asks for confirmation when a command uses redirection,
  even if a rule matches. The exact-form rule from the [Codex adapter](codex.md) applies here too.
- Shell commands default to `ask_user`. In non-interactive mode, the docs say `ask_user` is treated as `deny`.

As with Codex, install the wrapper outside every repo, in a folder the agent can't write to, and name it by absolute
path (Chapter 8).

## Running without a screen

Gemini CLI runs headless with `-p` (or whenever it isn't attached to a terminal):

```bash
gemini -s --approval-mode auto_edit --output-format json \
  -p "Read /path/to/planning/docs/handoffs/H-031-export.md and follow the prompt below its line. Start with the permission plan."
```

- `--output-format json` returns one object with the response and stats; a streaming JSON mode emits one event per
  line.
- Exit codes: `0` success, `1` error, `42` bad input, `53` turn limit reached.
- Because `ask_user` becomes `deny` without a screen, a command outside the rules fails instead of hanging. That's
  the behaviour you want (Chapter 8).
- **Resuming a session** to send answers or audit findings: I couldn't confirm the headless resume command from the
  docs I read. Until you've checked it, start a new run that points to the handoff plus a short "answers" file.

## Start prompt and report

Same as every Engineer: a two-line start prompt pointing to the handoff, a permission plan first, its own tests and
the gate through the wrapper, a report from the template, and nothing committed.

## Known quirks (from the docs, not yet from use)

- Approval-mode names differ between places: `auto_edit` on the command line, `autoEdit` in policy files.
- Checkpointing (snapshots before each file change, restored with `/restore`) is off by default. Turn it on in
  settings if you want an undo path inside a run; it doesn't replace the audit.
- Token caching is automatic with API-key login and, per the docs, not available with personal Google login. `/stats`
  shows the savings.
