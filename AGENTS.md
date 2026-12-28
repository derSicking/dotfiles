# AGENTS.md — `.dotfiles`

Clone to `$HOME/.dotfiles/`, then run `./install` from the repo root.

## How `install` works

`install` `cd`s to the repo root, then finds and runs every script named
`dotfile_setup` (all of them first), then every script named `dotfile_link`,
anywhere in the tree:

- **`dotfile_setup`** — one-time installs (nvm, tpm, oh-my-zsh, opencode config
  directory).
- **`dotfile_link`** — symlinks a repo subtree to its `$HOME` location, then
  removes the linked copy of itself.

Scripts resolve their own directory via `BASH_SOURCE`, but always invoke them
via `./install` — running one in isolation skips the setup-before-link ordering.

Symlink targets by directory:

| Repo dir             | Links to                                                    |
| -------------------- | ----------------------------------------------------------- |
| `home/`              | `$HOME/` (all files, including dotfiles)                    |
| `config/`            | `$HOME/.config/` (each subdirectory)                        |
| `local-bin/`         | `$HOME/.local/bin/`                                         |
| `desktopfiles/`      | `$HOME/.local/share/applications/desktopfiles`              |
| `darkman/`           | `$HOME/.local/share/darkman` (whole dir, replaces existing) |
| `oh-my-zsh/plugins/` | `$HOME/.oh-my-zsh/custom/plugins/`                          |

## Prerequisites

Packages listed in `stuff-to-install.md` must be installed **before** `install`.

## Theming gotcha

`config/waybar/theme.css`, `config/sway/theme.conf`, `config/rofi/theme.rasi`,
`config/dunst/dunstrc.d/theme.conf` are gitignored and regenerated at runtime by
darkman hooks (`darkman/45-waybar`, `darkman/50-sway-theme`, `darkman/35-rofi`,
`darkman/55-dunst`) from the committed
`theme-{light,dark}.*` variants. Edit the variants, never the generated files.
Per-window sway rules are auto-generated in `config/sway/config.d/` by
`local-bin/scripts/sway-window-rule`.

## Config linking quirks

- `config/dotfile_link` skips subdirectories already present in `~/.config/`.
- `config/opencode/dotfile_setup` installs `config/opencode/` as a
  whole-directory symlink at `~/.config/opencode`. If a real directory already
  exists, it migrates the runtime files into the repo and leaves a
  `*.pre-symlink` backup; it refuses to run while OpenCode is running. Runtime
  files (`node_modules/`, `service.json`, `tui.jsonc`, Herdr integration files)
  are gitignored; managed config is committed. This means tools like
  `opencode plugin add` write into the repo instead of replacing a file symlink.

## Special files at repo root

- `caps2esc.yaml` — `interception-tools` config; manually linked to
  `/etc/interception/udevmon.d/` (root).
- `usde` — custom XKB symbols file (US layout + German umlauts); manually linked
  to `/usr/share/X11/xkb/symbols/` (root).
- `70-intey-ny-bg14.rules` — udev rule that lets OpenTabletDriver use the graphics
  tablet; manually copied to `/etc/udev/rules.d/` (root).
- None of them has a `dotfile_link` script; putting them in place is a manual
  step.

## References & conventions

- nvim config is a standalone repo cloned to ~/.config/nvim by
  nvim/dotfile_setup.
- No build, test, lint, or typecheck tooling in this repo.
