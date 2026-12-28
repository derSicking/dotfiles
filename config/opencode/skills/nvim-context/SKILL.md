---
name: nvim-context
description:
  Use when the user refers to code they are looking at in their editor without
  naming a file — "this file", "the file I have open", "this function", "what I
  have selected", "where my cursor is", "look at my nvim". Reads the open
  buffer, cursor position and selection from the nvim running in the
  neighbouring tmux pane, and uses it as context for the answer. Not needed when
  the user already gave a path or pasted the code.
---

# Skill: nvim-context

Run the script in this skill's directory:

```sh
scripts/nvim-context.sh
```

It picks the nvim in the same tmux window (else the only running one) and prints
JSON. With several candidates it lists their sockets and exits 2: choose by cwd
and file, or ask, then pass the socket as the argument.

## Reading the result

- `selection`: active visual selection. This is what "this" means.
- `last_selection`: a previous selection, no longer active. It may be old. Use it
  only if the user mentions a selection or it clearly fits the question.
- `cursor`: 1-based line and column. Without a selection, "this" is usually the
  symbol or enclosing block here.
- `visible`: first and last line on screen.
- `windows`: all splits. If the current one is a file tree or terminal
  (`buftype` set), use the code split.
- `modified: true`: the file on disk is stale. `visible_text` holds the on-screen
  lines from the buffer; mention unsaved changes before editing the file.

Then read the file itself, plus whatever else the question needs, and answer.
Name the file and line you took as the subject, so a wrong guess is obvious.
Take a new snapshot for each new "this" question: the user keeps moving.

## Rules

- Read-only. Never send keys, run commands, or change buffers, cursor or files
  through the socket.
- Looking is not a request to edit. A question gets an answer.
