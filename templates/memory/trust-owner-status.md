---
name: trust-owner-status
description: When the Owner reports a step done ("PR merged"), don't re-verify broadly; at most one targeted check, stated up front with the reason
metadata:
  type: feedback
---

When the Owner says a step is done (for example "PR done and merged"), take it as fact and move on to the next step.

**Why:** <date>: after a merge, Claude ran several GitHub checks to confirm it anyway. The Owner: "When I said
'PR done and merged', why waste all those tokens?"

**How to apply:** check only if a gate depends on it, with one command, and say why in one line first. Never chase
side issues without asking. Related: [[context-hygiene]].
