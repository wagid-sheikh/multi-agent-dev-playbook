# LinkedIn post

<!-- About 2,100 characters (LinkedIn limit 3,000). Copy from the line below the heading. -->

In six weeks, two AI agents and I put a real operations system into production for my business. My part was decisions, approvals and one command per release.

I run a retail customer-service business with outlets in Delhi and Haryana. Our numbers lived in a franchise CRM, Google Sheets and WhatsApp. Since 19 October, Claude (planning, decisions, audits) and Codex (building) have shipped:

📊 A daily sales report and owner pack: sales and collections against targets, pending orders, one e-mail every evening
💳 Package payments read from the CRM statement, plus checks for overpayments and orders that change after the fact
📞 Daily customer call lists for each outlet, to win back customers who stopped coming
🩺 A 7:30 health check of every scheduled job, which Claude reads at the start of each session
🔐 Encrypted nightly backups, a server clean-up, security fixes, and CI on PostgreSQL 18
🔌 An API with login and hardening, and database-level tenant isolation now under way, so other franchisees can use the platform

By the numbers: 50 handoffs, 48 planning sessions, 26 product decisions and 43 backend decisions written down, 128 backend commits. 13 of 42 audited handoffs needed a second round, and each one was fixed before it was committed.

It didn't start well. Codex asked for permission every five to ten minutes, and I copied questions between two chat windows. What fixed it:
1. Roles: Claude is the Brain, Codex is the hands, I decide.
2. Handoffs are files, with the rule "don't guess, ask".
3. Every session opens with a three-line "Where we left off" box and closes with a wrap-up.
4. Read-only audits tied to the exact code. The commit script refuses anything else.
5. A wrapper script that makes common commands safe to pre-approve. Now Claude drives Codex itself: it answered 38 of 41 permission requests in the trial.

I've written the method up as an open playbook: eleven chapters, setup pages for Codex, Gemini and Claude, and copy-ready templates. MIT licensed.

👉 https://github.com/wagid-sheikh/multi-agent-dev-playbook

#AIEngineering #ClaudeCode #Codex #SmallBusiness #SoftwareEngineering
