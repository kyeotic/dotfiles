---
name: handoff
description: Write a handoff prompt for another agent to pick up the current work or carry out the plan just agreed.
argument-hint: 'What will the next session be used for?'
disable-model-invocation: true
---

Write a handoff prompt, as a markdown document, so a fresh agent can continue the work. That may be carrying on the current conversation or carrying out a plan that was just agreed. Save it to the temporary directory of the user's OS (`$TMPDIR`, else `/tmp`; `%TEMP%` on Windows) - not the current workspace - and give the user the path.

The user will copy and paste it into the new session themselves. Make it self-contained, and do not start or message another agent yourself.

Write it for a highly capable, trusted agent. Give it the goal, where things stand, what has been decided and why, and what is left. Don't be overly defensive: no piles of warnings, no step-by-step hand-holding, no checklists for re-verifying what is already settled. Trust the agent to work out the details.

Do not duplicate content already captured in other artifacts (specs, plans, ADRs, issues, commits, diffs). Reference them by path or URL instead.

Redact any sensitive information, such as API keys, passwords, or personally identifiable information.

If the user passed arguments, treat them as a description of what the next session will focus on and tailor the doc accordingly.
