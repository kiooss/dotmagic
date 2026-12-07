# bin/bootstrap — one-shot new-machine setup — design

## Intent

On a new Mac, after `git clone … ~/.dotfiles`, one command brings the machine
to the fully configured state, **without missing a step**. Missing steps on a
machine swap is the problem being solved; convenience is secondary.

The previous bootstrap (`bin/dotmagic` + `install/`) was retired in `38dc5c67`
(2026-07-08) because it rotted: dead `git://` clones, unused `ubuntu.sh`,
orphan language scripts, interactive prompts. This design avoids that by
keeping the steps in exactly one place and making drift visible.

## Goals

- Covers every setup step, including the ones the README never listed.
- Safe to re-run any number of times; a re-run on a finished machine changes
  nothing.
- Ends with a summary, one row per step: ✅ already done / 🔧 done this run /
  ❌ not done (with a hint when a human must act).
- **Extremely concise code** (user requirement): one generic `step` runner,
  one line per step; target ~50–60 lines total.
- `--check`: report the same table without changing anything. Usable on the
  current machine to detect drift.

## Non-goals / anti-goals

- No Dock/macOS `defaults` tuning — `bin/config-dock.sh` stays out (user call).
- No interactive questions (the old script's prompts were part of why it died).
  Password prompts from `sudo` (Homebrew installer, pkg casks like zoom) are
  the only interaction.
- Never writes secret values; never runs `dotlink sync --force` on its own.
- Not cross-platform. macOS only.
- Anti-goal: a second list of steps that can drift from the script. The README
  Install section shrinks to "clone, then `bin/bootstrap`".

## Approaches considered

- **A. Plain sequential script** relying on each tool's own idempotency.
  Smallest (~80 lines), but the output is a wall of logs; you still have to
  read it to know whether something was missed.
- **B. Check-then-apply per step + summary + `--check`.** Idempotency needs
  the checks anyway, so the extra cost is mostly the summary. Directly serves
  "don't miss a step". **Picked by the user**, then trimmed for concision:
  generic one-line steps, three states instead of five, no dependency
  tracking, no `dotlink status`.
- **C. `dotlink setup` subcommand.** One fewer entry point, but mixes brew,
  sudo and `defaults` into what is purely a link engine. Rejected.

## Steps (in order)

Each step is one line: `step <name> <check-cmd> <apply-cmd> [hint]`. The
runner: check passes → ✅; under `--check`, or apply fails, or check still
fails after apply → ❌ + hint; else 🔧.

1. **Preflight** — macOS; repo lives at `~/.dotfiles` (dotlink hardcodes it).
   (No CLT check: `git clone` already forced it, and the Homebrew installer
   installs CLT itself.)
2. **Homebrew** — install with the official installer if `brew` is absent;
   `eval "$(brew shellenv)"` for the rest of the run.
3. **Links** — `bin/dotlink sync`. Runs *before* `brew bundle` so apps like
   Karabiner can't create a real `~/.config/<app>/` first and block the link.
   Conflicts (a real file already in place) → ❌ with the
   `dotlink sync --force` hint, not auto-forced. The link check is ~3 inline
   lines in bootstrap (no new dotlink subcommand).
4. **Brewfile** — check `brew bundle check`; apply
   `brew bundle install --no-upgrade` (re-runs must not upgrade everything).
5. **share permissions** — `chmod go-w "$(brew --prefix)/share"`
   (else compinit rejects zsh-completions).
6. **oh-my-zsh** — `git clone --depth=1` into `~/.oh-my-zsh`. Not the official
   installer: it rewrites `.zshrc` and runs `chsh`.
7. **tmux plugins** — clone tpm into `~/.config/tmux/plugins/tpm` (gitignored
   dir in the repo), then install the plugins declared in `tmux.conf`.
8. **Neovim plugins** — headless lazy.nvim install.
9. ~~terminfo~~ — dropped: macOS ships `tmux-256color`, `tmux` and
   `xterm-256color` (with italics); this machine has no `~/.terminfo`.
10. **Hammerspoon config path** — `defaults write org.hammerspoon.Hammerspoon
    MJConfigFile "~/.config/hammerspoon/init.lua"`; check via `defaults read`.
11. **Local (gitignored) files** — one row each:
    - `~/.zshrc.local` ← `dotconfig/zsh/.zshrc.local.template`
    - `~/.config/karabiner/.env` ← `.env.template`
    Check: file exists and differs from its template. Apply: copy the
    template if missing. A copied-but-unedited file stays ❌ "fill in" across
    re-runs until actually edited.
12. **Manual reminders** — a few plain `echo` lines at the end, not checked:
    grant Accessibility to Hammerspoon and AeroSpace, approve the Karabiner
    driver extension, restart Hammerspoon so step 10 takes effect.

Failure handling: a failed step doesn't abort the run. No dependency
tracking — a step whose prerequisite failed simply fails its own check (❌).
Exit status is 1 if any row is ❌; on a new machine that includes unfilled
local files until they're edited.

## Calls made by Claude (correct any)

- Name/location `bin/bootstrap`; bash, 3.2-safe (stock macOS bash), shellcheck
  clean.
- `local_config.lua` is dropped from setup: `init.lua:26` requires it, but the
  value is only read by commented-out code, and every module that needs it
  (`brew_watcher`, `caffeine`, `url_bookmarks`, `watcher`, `util.iMessage`,
  `util.sendSlackMessage`) is disabled or has no callers. Remove that
  `require` line, and switch the three commented-out uses (lines 174, 240,
  244) to an inline `require("local_config")` so re-enabling still works. No
  template, no bootstrap row; the gitignore entry stays for those modules.
- `.zshrc` reads `~/.zshrc.local` (confirmed on this machine); the
  `/dotconfig/zsh/.zshrc.local` gitignore entry is stale and gets corrected.
- Update README (Install section) and CLAUDE.md ("no bootstrap script" line).
- Work on branch `bootstrap`, merged via PR.

## Left to the builder

- Exact tpm plugin-install invocation (whether it needs a tmux server).
- Exact headless lazy.nvim command and its "done" check.
- Confirm `--no-upgrade` and `brew bundle check` behavior on Homebrew 7.

## Verification

- `shellcheck bin/bootstrap`.
- On this machine: `bin/bootstrap --check` should be all ✅; then a real run should report no 🔧 rows.
- A true fresh-machine run can't be done here; it needs a new macOS user
  account or a new Mac. Called out in the PR.
