---
name: simplify-pass
description: Pass over the current diff looking for simplifications that leave net less code, such as overdefensive validation, overly general functions, one-time-use helpers and low-value tests. Use when asked for a simplification pass, or to simplify, trim or cut down a diff.
---

Do a pass through the diff and look for simplification opportunities. A simplification here means the result is net less code.

The diff is the work under discussion. If that is not clear from the conversation, use the current branch's changes against its base, uncommitted changes included.

Look for:

- **Overdefensive validation.** Checks for things already asserted earlier in the flow, or for failures that would produce an acceptable error downstream anyway.
- **Overly generalized functions.** Parameters, options or abstractions that serve a single caller or a case that does not exist yet.
- **Small one-time-use helpers.** A function called from one place that reads better inlined.
- **Tests that are redundant or not valuable enough.** Ones that repeat another test's coverage, or assert something that cannot realistically break.

Apply the simplifications you find, then list what you removed and why in a line each. If one would change behaviour that something may rely on, raise it instead of applying it.

There may be none. If so, just say so. Do not invent changes to have something to show.
