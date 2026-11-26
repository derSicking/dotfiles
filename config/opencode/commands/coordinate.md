---
description: Coordinate this repo with Herdr worktrees and child agents
agent: coordinator
---

Coordinate this repository with Herdr.

Focus: $ARGUMENTS

Inspect the repo, propose a task split, and ask before dispatching if the tasks
are not obvious. Use `herdr-worktree` for every worktree. Start one child agent
per independent task, wait for them, and report the results. Do not edit code
yourself.
