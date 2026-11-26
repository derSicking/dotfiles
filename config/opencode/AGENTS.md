# Global agent instructions

## Herdr worktrees

Herdr uses one worktree root: `~/Projects/.herdr-worktrees`. That directory is
pre-approved for `external_directory` in OpenCode, so creating or opening a
checkout there does not require a permission prompt.

When creating a worktree, run this from the main checkout:

```sh
repo=$(git rev-parse --show-toplevel)
herdr worktree create --cwd "$repo" --branch task/<slug> --label <name> --no-focus
```

Parse `.result.root_pane.pane_id` from the JSON. Do not create project-local
`.worktrees` directories. Do not create worktrees unless the user or a
coordinator explicitly asks for that topology.

From a linked worktree, resolve the main checkout first:

```sh
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
herdr worktree create --cwd "$main" --branch task/<slug> --label <name> --no-focus
```

One writer per worktree. To start a child:

```sh
herdr agent start <name> --kind opencode --pane <pane_id>
herdr agent prompt <name> "<task>"
herdr agent wait <name> --until idle --until done --timeout 600000
```

Herdr's worktree root is a shared convention, not a repository setting.
