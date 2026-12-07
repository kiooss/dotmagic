# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

Personal dotfiles ("DOTMAGIC", `kiooss/dotmagic`) for macOS. Editor is Neovim, shell is zsh + oh-my-zsh, multiplexer is tmux. There is no build/test step — the "deploy" is a symlink farm into `$HOME` (via `bin/dotlink sync`) plus a `brew bundle` install pass.

## Top-level layout (only the non-obvious bits)

- Setup is `bin/bootstrap` after cloning to `~/.dotfiles` (re-runnable; `--check` only reports). Each setup step is one `step <name> <check> <apply> [hint]` line in it — add new setup steps there, not to the README. Update with `git pull --rebase --autostash`.
- `bin/dotlink` — the symlink engine (subcommands: sync / add / unlink). It scans two roots and links into `$HOME`:
  - `link/*.symlink` → `~/.<basename-without-symlink>` (e.g. `link/zshenv.symlink` → `~/.zshenv`)
  - `dotconfig/<name>/` → `~/.config/<name>/` (every XDG config, macOS-only ones included; there is no separate mac root)
  Pass `--force` to back up existing real files into `~/.backup/` before relinking. Without `--force`, existing non-symlink files are skipped with a warning. `dotlink add <tool>` adopts an existing `~/.config/<tool>/` into `dotconfig/`; `dotlink unlink <tool>` reverses it.
- `Brewfile` — declarative Homebrew bundle (taps + brews + casks), the single source of truth for packages. Apply with `brew bundle --file=Brewfile`. This includes the third-party zsh pieces (powerlevel10k, zsh-autosuggestions, zsh-syntax-highlighting, zsh-completions) and `git-when-merged`. `.zshrc` sources them from `$HOMEBREW_PREFIX/share/` right after oh-my-zsh, not through OMZ's `plugins=()` / `ZSH_THEME`. The repo has no git submodules.
- `dotconfig/hammerspoon/` — Hammerspoon Lua config, linked to `~/.config/hammerspoon/` by `dotlink sync` like any other config. Hammerspoon reads it from there because of a one-time per-machine `defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"` (it only takes effect after Hammerspoon restarts). There is no `~/.hammerspoon`. `hs.configdir` and the process cwd are this directory, so `./icons/…` and `Spoons/` resolve relative to it.

## Working with symlinked configs

Files under `dotconfig/` and `link/` are **hardlinked or symlinked** into `$HOME` after `dotlink sync` runs. Editing the repo file edits the live config in-place — there is no copy step. To verify a file is actually live: `stat -f '%i' <repo-path> <home-path>` and compare inodes, or `readlink ~/.config/<name>`.

After editing a tool's config, reload that tool — do not assume a shell restart picks it up:

| Tool | Reload command |
|---|---|
| AeroSpace (`dotconfig/aerospace/aerospace.toml`) | `aerospace reload-config` (exits non-zero on TOML/binding errors — use as a validator; needs AeroSpace.app running, otherwise "Can't connect to AeroSpace server") |
| Karabiner-Elements (`dotconfig/karabiner/karabiner.json`) | Auto-reloads on file change. JSON is sensitive — edit via Python/jq, not freehand. When rewriting the whole file, dump with `json.dump(d, f, indent=2, ensure_ascii=False)` + a trailing `\n` — the file is 2-space-indented with literal (non-escaped) unicode, so `indent=4` or default `ensure_ascii=True` reformats every line and produces a multi-thousand-line diff for a one-line change. |
| Hammerspoon (`dotconfig/hammerspoon/*.lua`) | Menubar → Reload Config. IPC (`hs -c …`) is usually **disabled**, so remote reload from a shell returns exit 69 — ignore. |
| tmux (`dotconfig/tmux/`) | `tmux source-file ~/.config/tmux/tmux.conf` or `prefix-r` if bound. |
| Neovim (`dotconfig/nvim/`) | Restart nvim; plugin changes need `:Lazy sync`. |

## Modifier-key topology (important context for any keybinding edit)

Three layers cooperate, in this order:

1. **Karabiner** (`dotconfig/karabiner/karabiner.json`)
   - `caps_lock` → `left_control`
   - `right_control` → Hyper, emitted as `cmd+alt+ctrl` (held)
   - `application` and `scroll_lock` → `fn`
   - Other complex rules: Space→`,Esc/Ctrl-[ → eisuu (IME toggle), right-shift+letter app launcher, etc.
2. **AeroSpace** (`dotconfig/aerospace/aerospace.toml`) — owns all `cmd-alt-ctrl-<key>` bindings (workspace switch, focus, move, app launch via `exec-and-forget`). `cmd-alt-ctrl-shift-<key>` is the "with shift" variant.
3. **Hammerspoon** (`dotconfig/hammerspoon/init.lua`) — handles non-Hyper bindings only (cmd+arrows for clipboard/audio, cmd+shift+letters for focus/clipboard, etc.). The old `hyper.lua` modal is no longer wired in but the file remains for re-enabling.

When adding an AeroSpace binding, search for the key first — `cmd-alt-ctrl-comma` already means `layout accordion`, for example. Live app launchers are the right-shift+letter rules in Karabiner (layer 1); the AeroSpace `exec-and-forget` launcher block exists but is commented out.

## Git workflow notes

- Commit messages in this repo are intentionally terse and lowercase (`update.`, `install cargo.`, `disable markdownlint.`). Match that style — don't write multi-paragraph commits unless the change really warrants it.
- Several config files are gitignored because they hold local secrets/state — `dotconfig/hammerspoon/local_config.lua`, `dotconfig/hammerspoon/private.lua`, `dotconfig/karabiner/.env`. `~/.zshrc.local` is the same kind of file but lives outside the repo (template: `dotconfig/zsh/.zshrc.local.template`). Do not commit examples that overwrite these.

## What this repo is *not*

- No CI and no task runner. Checks are run by hand: `shellcheck <script>` for bash/sh scripts in `bin/` (shellcheck is in the Brewfile; it can't parse zsh, so use `zsh -n` for those), `sh test/ai-light.test.sh` for `bin/ai-light`, and `bash test/bootstrap.test.sh` for `bin/bootstrap`. Formatting is `.editorconfig` only (2-space indent, tab for `*.snippets`). Do not invent commands like `npm test` or `make lint` — they don't exist.
- No package metadata (`package.json`, `Cargo.toml` at root, etc.). The only manifest is `Brewfile`.
