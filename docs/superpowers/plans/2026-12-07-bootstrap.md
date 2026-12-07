# bin/bootstrap Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** One re-runnable command that brings a new Mac from "repo cloned to `~/.dotfiles`" to fully configured, ending with a ✅/🔧/❌ row per step; `--check` reports without changing anything.

**Architecture:** A single bash script `bin/bootstrap`: a generic `step <name> <check> <apply> [hint]` runner, three small check helpers, then one `step` line per setup step and a summary. The file is sourceable (stops after the function definitions) so `test/bootstrap.test.sh` can unit-test the runner and helpers without running any step.

**Tech Stack:** bash (macOS system bash 3.2), Homebrew/`brew bundle`, git, jq, tpm, lazy.nvim.

**Spec:** `docs/superpowers/specs/2026-12-07-bootstrap-design.md`

**Deviations from the spec (decided while planning, flagged to the user):**
- **terminfo step dropped.** macOS already ships `tmux-256color`, `tmux` and `xterm-256color` (with italics); this machine has no `~/.terminfo` and works. `resources/` is untouched.
- **Xcode CLT preflight dropped.** `git clone` on a fresh Mac already forces the CLT install, and the Homebrew installer installs CLT itself.

## Global Constraints

- `bin/bootstrap` is **extremely concise** (user requirement): ≤ 60 lines including comments.
- `#!/usr/bin/env bash`, bash 3.2-safe (no `declare -A`, `mapfile`, `${var,,}`); `shellcheck bin/bootstrap` clean.
- Row marks are exactly `✅` (already done), `🔧` (done this run), `❌` (not done). No other states, no dependency tracking.
- No interactive prompts except `sudo` password prompts (Homebrew installer, pkg casks).
- Never writes secret values; never runs `dotlink sync --force`.
- `brew bundle` always with `--no-upgrade` (both `check` and `install`).
- Exit status: 1 if any row is ❌, else 0. Usage errors exit 2.
- Repo must be at `~/.dotfiles` (dotlink hardcodes it).
- Commit messages: terse, lowercase, trailing period (`bootstrap: add runner.`).

## Review Focus

1. **A typo'd flag (`bin/bootstrap --chek`)** must not fall through to a real run — print usage, exit 2, change nothing. (Task 2 test)
2. **Repo cloned somewhere else (`~/src/dotmagic`)** — refuse before any step with a clear message, exit 1. (Task 2 test)
3. **Fresh Mac with no `~/.config`** — the links step must create it; `ln` into a missing dir fails. (Task 2: apply string includes `mkdir -p ~/.config`)
4. **`brew bundle check` printing tap deprecation warnings** (seen on this machine: `tabularisdb/homebrew-tabularis`) — only the exit code counts; output is discarded by the runner. (Task 1 test: noisy-but-passing check is ✅)
5. **Run from another cwd (`cd /tmp && ~/.dotfiles/bin/bootstrap`)** — every relative path (`Brewfile`, `link/`, `dotconfig/`) must resolve against the repo. (Task 2: `cd` to the repo root before preflight; Task 2 verification runs from `/tmp`)

---

### Task 1: `step` runner and check helpers

**Files:**
- Create: `bin/bootstrap` (definitions + source guard only in this task)
- Create: `test/bootstrap.test.sh`

**Interfaces:**
- Produces (globals): `CHECK` (non-empty = report only), `FAIL` (set to `1` on any ❌), `SUMMARY` (rows, each ending in a real newline).
- Produces: `step <name> <check> <apply> [hint]` — `eval`s `<check>` with stdout+stderr discarded. Passes → row `✅ <name>`. Else, if `CHECK` set → `❌`; else `eval <apply>` (output visible), then re-`eval <check>` (silenced): apply ok and check passes → `🔧 <name>`, otherwise `❌`. A `❌` row is `❌ <name>` plus ` — <hint>` when a hint is given, and sets `FAIL=1`.
- Produces: `linked` — 0 iff every `link/*.symlink` has `~/.<basename without .symlink>` `-ef` it, and every `dotconfig/*/` has `~/.config/<dirname>` `-ef` it. Paths relative to cwd (the repo root).
- Produces: `plugins_ok` — 0 iff each `set -g @plugin '<owner>/<repo>[#ref]'` line in `~/.config/tmux/tmux.conf` has a directory `~/.config/tmux/plugins/<repo>` (`catppuccin/tmux#v2.3.0` → `tmux`).
- Produces: `nvim_ok` — 0 iff `~/.config/nvim/lazy-lock.json` exists and every top-level key (via `jq -r 'keys[]'`) has a directory `~/.local/share/nvim/lazy/<key>`.
- Source guard: right after the definitions, `[ "${BASH_SOURCE[0]}" = "$0" ] || return 0`.

- [ ] **Step 1: Write the failing tests** in `test/bootstrap.test.sh`

Style: copy `test/ai-light.test.sh` — `set -u`, `root=…`, a `check <desc> <expected> <actual>` helper, `fails` counter, `exit $((fails > 0))`. Each test uses a fresh `mktemp -d` as `T`; helper tests set `HOME=$T/home` and `cd` into a fake repo under `$T`. Source with `. "$root/bin/bootstrap"`; reset `SUMMARY= FAIL= CHECK=` before each runner test. `last` = `printf '%s' "$SUMMARY" | tail -1`.

```bash
# runner
step ok true "touch $T/applied";                 check "pass → ✅, no apply"  "✅ ok|no"   "$(last)|$([ -e $T/applied ] && echo yes || echo no)"
step noisy 'echo warn >&2; true' false;           check "noisy pass → ✅"       "✅ noisy"    "$(last)"
step fix "[ -f $T/f ]" "touch $T/f";              check "fixed → 🔧"            "🔧 fix"      "$(last)"
step nofix false true 'fill in X';                check "still failing → ❌+hint" "❌ nofix — fill in X|1" "$(last)|$FAIL"
step bad false false;                             check "apply fails → ❌"      "❌ bad"      "$(last)"
CHECK=1; step chk "[ -f $T/g ]" "touch $T/g";     check "--check: ❌, no apply" "❌ chk|no"  "$(last)|$([ -e $T/g ] && echo yes || echo no)"
# helpers (fake repo with link/foo.symlink and dotconfig/bar/)
linked; check "linked: missing → 1" 1 $?    # then ln -s both into $HOME / $HOME/.config
linked; check "linked: all linked → 0" 0 $?
# tmux.conf with @plugin 'tmux-plugins/tpm' and 'catppuccin/tmux#v2.3.0'; only plugins/tpm exists
plugins_ok; check "plugins: tmux missing → 1" 1 $?   # then mkdir plugins/tmux
plugins_ok; check "plugins: all present → 0" 0 $?
nvim_ok; check "nvim: no lock → 1" 1 $?     # then lock {"a":{},"b":{}} with only lazy/a
nvim_ok; check "nvim: b missing → 1" 1 $?   # then mkdir lazy/b
nvim_ok; check "nvim: all present → 0" 0 $?
```

- [ ] **Step 2: Run to verify it fails**

Run: `bash test/bootstrap.test.sh`
Expected: fails — `bin/bootstrap: No such file or directory`.

- [ ] **Step 3: Implement** `step`, `linked`, `plugins_ok`, `nvim_ok` and the source guard in `bin/bootstrap` (`chmod +x`). Header comment: one line on purpose + usage `bin/bootstrap [--check]`. For `plugins_ok`/`nvim_ok`, a `while read` loop at the end of a pipeline whose `return 1` sets the function's status is fine (bash 3.2: last pipeline element's status).

- [ ] **Step 4: Run to verify it passes**

Run: `bash test/bootstrap.test.sh && shellcheck bin/bootstrap`
Expected: every line `ok`, exit 0; shellcheck silent.

- [ ] **Step 5: Commit**

```bash
git add bin/bootstrap test/bootstrap.test.sh
git commit -m "bootstrap: add step runner and checks."
```

---

### Task 2: Steps, preflight, summary, docs

**Files:**
- Modify: `bin/bootstrap` (everything after the source guard)
- Modify: `test/bootstrap.test.sh` (two CLI tests)
- Modify: `README.md` (Install section), `CLAUDE.md` (setup line, tests line, gitignored-files line), `.gitignore` (drop `/dotconfig/zsh/.zshrc.local`)

**Interfaces:**
- Consumes: `step`, `linked`, `plugins_ok`, `nvim_ok`, `CHECK`, `FAIL`, `SUMMARY` from Task 1.

- [ ] **Step 1: Write the failing CLI tests** (append to `test/bootstrap.test.sh`; these run the script, not source it — both exit before any step)

```bash
out=$(bash "$root/bin/bootstrap" --chek 2>&1); check "bad flag → exit 2" 2 $?
check "bad flag → usage" "usage: bin/bootstrap [--check]" "$out"
out=$(HOME=$T/home bash "$root/bin/bootstrap" --check 2>&1); check "repo not at ~/.dotfiles → exit 1" 1 $?
check "repo not at ~/.dotfiles → message" "bootstrap: needs macOS and the repo at ~/.dotfiles" "$out"
```

- [ ] **Step 2: Run to verify they fail**

Run: `bash test/bootstrap.test.sh`
Expected: the four new checks FAIL (the sourced-only script exits 0 with no output); the Task 1 checks still `ok`.

- [ ] **Step 3: Implement the main body**, in this order:

1. Args: `--check` → `CHECK=1`; no args → real run; anything else → `usage: bin/bootstrap [--check]` on stderr, exit 2.
2. Preflight: `cd` to the script's repo root (`"$(dirname "$0")/.."`), then require `uname` = `Darwin` and `$PWD -ef ~/.dotfiles`; else print `bootstrap: needs macOS and the repo at ~/.dotfiles` to stderr, exit 1.
3. `[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"` (fresh shell before `~/.zshenv` is linked).
4. The steps, exactly these names/strings, in this order (check / apply / hint):

| name | check | apply | hint |
|---|---|---|---|
| `Homebrew` | `command -v brew` | `sudo -v && NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" && eval "$(/opt/homebrew/bin/brew shellenv)"` | |
| `links` | `linked` | `mkdir -p ~/.config && bin/dotlink sync` | `conflicts listed above; bin/dotlink sync --force backs them up to ~/.backup` |
| `Brewfile` | `brew bundle check --no-upgrade --file=Brewfile` | `brew bundle install --no-upgrade --file=Brewfile` | |
| `brew share perms` | `[ -z "$(find "$(brew --prefix)/share" -maxdepth 0 -perm +022)" ]` | `chmod go-w "$(brew --prefix)/share"` | |
| `oh-my-zsh` | `[ -f ~/.oh-my-zsh/oh-my-zsh.sh ]` | `git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh` | |
| `tmux plugins` | `plugins_ok` | `P=~/.config/tmux/plugins; { [ -d "$P/tpm" ] \|\| git clone --depth=1 https://github.com/tmux-plugins/tpm "$P/tpm"; } && "$P/tpm/bin/install_plugins"` | |
| `nvim plugins` | `nvim_ok` | `nvim --headless "+Lazy! sync" +qa` | |
| `Hammerspoon config path` | `[ "$(defaults read org.hammerspoon.Hammerspoon MJConfigFile)" = "~/.config/hammerspoon/init.lua" ]` | `defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"` | |
| `~/.zshrc.local` | `[ -f ~/.zshrc.local ] && ! cmp -s ~/.zshrc.local dotconfig/zsh/.zshrc.local.template` | `cp -n dotconfig/zsh/.zshrc.local.template ~/.zshrc.local` | `fill in ~/.zshrc.local` |
| `karabiner .env` | `[ -f dotconfig/karabiner/.env ] && ! cmp -s dotconfig/karabiner/.env dotconfig/karabiner/.env.template` | `cp -n dotconfig/karabiner/.env.template dotconfig/karabiner/.env` | `fill in dotconfig/karabiner/.env` |

   Pass each check/apply as a single-quoted string (evaluated by `step`); the literal `~` inside double quotes in the Hammerspoon strings is intentional (macOS stores it unexpanded).
5. Print `$SUMMARY`, then one footer line: `manual: grant Accessibility to Hammerspoon + AeroSpace, approve the Karabiner driver, restart Hammerspoon.` Exit `${FAIL:-0}`.

- [ ] **Step 4: Run tests + lint**

Run: `bash test/bootstrap.test.sh && shellcheck bin/bootstrap && wc -l < bin/bootstrap`
Expected: all `ok`; shellcheck silent; line count ≤ 60.

- [ ] **Step 5: Verify on this machine** (already fully set up, so nothing may be applied)

Run: `cd /tmp && ~/.dotfiles/bin/bootstrap --check; echo "exit=$?"`
Expected: 10 rows, all `✅`, then the footer; `exit=0`.

Run: `cd /tmp && ~/.dotfiles/bin/bootstrap; echo "exit=$?"`
Expected: identical output (no `🔧`, no apply output, no sudo prompt); `exit=0`.

- [ ] **Step 6: Docs**

- `README.md` Install block becomes: clone to `~/.dotfiles`, then `~/.dotfiles/bin/bootstrap` with a comment `# re-runnable; --check reports without changing anything`. Delete the `chmod`, `dotlink sync`, `defaults write` lines (now steps). The toolchains sentence drops `oh-my-zsh` (now installed by bootstrap).
- `CLAUDE.md`: the "Setup is manual (no bootstrap script)…" bullet becomes: setup is `bin/bootstrap` (re-runnable, `--check` = report only); each setup step is one `step <name> <check> <apply> [hint]` line there — add new steps to it, not to the README. In "What this repo is *not*", add `bash test/bootstrap.test.sh` next to the ai-light suite (and drop "the only test suite"). In the gitignored-files bullet, replace `dotconfig/zsh/.zshrc.local` with `~/.zshrc.local` (lives outside the repo; template at `dotconfig/zsh/.zshrc.local.template`).
- `.gitignore`: delete the `/dotconfig/zsh/.zshrc.local` line (`.zshrc` reads `~/.zshrc.local`, outside the repo).

- [ ] **Step 7: Commit**

```bash
git add bin/bootstrap test/bootstrap.test.sh README.md CLAUDE.md .gitignore
git commit -m "bootstrap: add setup steps, document it."
```

---

### Task 3: Hammerspoon starts without `local_config.lua`

**Files:**
- Modify: `dotconfig/hammerspoon/init.lua:26,174,240,244`

- [ ] **Step 1: Edit**
  - Delete line 26: `local localConfig = require("local_config")`.
  - In the three commented-out lines, replace `localConfig.` with `require("local_config").`:
    174 `--   openUrl(require("local_config").urls.redmine, true)`,
    240 `-- weather:init(require("local_config").weather.apiKey)`,
    244 `-- vpnWatcher:init(require("local_config").vpn_watcher.localIp, function()`.

- [ ] **Step 2: Verify**

Run: `grep -n 'localConfig' dotconfig/hammerspoon/init.lua; grep -nE '^[^-]*require\("local_config"\)' dotconfig/hammerspoon/init.lua; nvim --headless -c 'lua io.stdout:write(loadfile("dotconfig/hammerspoon/init.lua") and "parse ok\n" or "ERR\n")' +qa`
Expected: both greps print nothing; last line `parse ok`.

Manual (user, GUI — IPC is disabled): rename `~/.config/hammerspoon/local_config.lua` aside, Menubar → Reload Config, confirm no error, rename it back.

- [ ] **Step 3: Commit**

```bash
git add dotconfig/hammerspoon/init.lua
git commit -m "hammerspoon: don't require local_config at startup."
```

---

### After all tasks

Push `bootstrap` and open a PR (master is protected). PR body states the one thing not verifiable here: a true fresh-machine run (new macOS user account or new Mac).
