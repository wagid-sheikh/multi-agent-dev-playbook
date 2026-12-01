# LinkedIn post (draft)

<!-- About 1,800 characters. -->

For five weeks I was the most expensive clipboard in my own project.

I build a CRM with two AI agents: Claude plans, Codex writes most of the backend. In the first weeks the engineering
agent asked for permission every five to ten minutes. I copied its questions to Claude and the answers back. Every
new chat started from zero, and Claude re-asked questions I had already answered.

What fixed it wasn't a smarter model. It was splitting the work into roles:

🧠 Claude is the Brain: it debates options with me, records decisions, writes the brief and audits the result.
🛠️ Codex is the hands: it builds exactly what the brief says, and stops to ask instead of guessing.
👤 I decide, approve and commit. Nothing else.

The five practices that mattered most:

1. Handoffs are files, not chat messages: a goal, a table of cases, the files it may touch, and "don't guess, ask".
2. Every session starts from a three-line "Where we left off" box that a script prints, and ends with a wrap-up that
   rewrites it.
3. The Brain audits the uncommitted code, read-only, before anything is committed. 13 of my first 42 handoffs needed
   a second round.
4. Permissions are decided once. A small wrapper script makes the common commands safe to pre-approve, so the
   engineer runs straight through.
5. One place for each kind of truth, and a rule for which wins when two disagree.

The cost result came as a side effect: shorter chats, no re-decided questions, no relaying. In a trial where Claude
drove the engineer, it answered 38 of 41 permission requests itself, and the rest came to me.

I've written it up as an open playbook: eleven short chapters, setup pages for Codex, Gemini and Claude as the
engineer, and copy-ready templates. MIT licensed.

👉 https://github.com/wagid-sheikh/multi-agent-dev-playbook

#AIEngineering #ClaudeCode #Codex #SoftwareEngineering #DeveloperProductivity
