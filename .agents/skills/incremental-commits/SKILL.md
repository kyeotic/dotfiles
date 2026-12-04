---
name: incremental-commits
description: Break the current work down into a series of incremental, reviewable commits stacked on top of each other. Use when asked to split work into commits, commit incrementally, or break up a large change or mega commit.
---

Break this work down into incremental commits on top of each other.

The work is whatever is under discussion: usually the uncommitted changes, or a single large commit the user wants split. If it is already committed, ask before rewriting history that has been pushed.

Sizing:

- Nothing too small. A commit that only renames a variable or adds an unused function is not worth a reviewer's attention on its own.
- No mega commit either.
- Prioritize each commit shipping a piece of incremental work that is reviewable by itself: a reader can understand what it does and why without the commits after it.

Order the commits so each one builds on the last, and the tree builds and passes tests at every commit where that is practical. Use `git add -p` or path-level staging to split changes within a file.

Write each commit message for the change in that commit, following the repo's conventions (`git log` shows them).

Commit only. Do not push.

When done, show the resulting list (`git log --oneline <base>..HEAD`) and confirm nothing is left uncommitted that should have been included.
