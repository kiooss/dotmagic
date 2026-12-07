#!/bin/bash
# bootstrap test suite. Run: bash test/bootstrap.test.sh
#
# Sources bin/bootstrap (which stops after its function definitions), so no
# setup step ever runs. Each test gets a fresh temp dir; helper tests point
# HOME at it.
# shellcheck disable=SC2317 # -x follows bin/bootstrap to its final exit, which sourcing never reaches
set -u

root=$(cd "$(dirname "$0")/.." && pwd)
fails=0

check() { # check <desc> <expected> <actual>
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s\n       expected: [%s]\n       actual:   [%s]\n' "$1" "$2" "$3"
    fails=$((fails + 1))
  fi
}
last() { printf '%s' "$SUMMARY" | tail -1; }
exists() { [ -e "$1" ] && echo yes || echo no; }
fresh() { T=$(mktemp -d); SUMMARY='' FAIL='' CHECK=''; }

# shellcheck source=SCRIPTDIR/../bin/bootstrap
. "$root/bin/bootstrap"

# --- step runner
fresh; step ok true "touch $T/applied"
check "pass → ✅, apply not run" "✅ ok|no" "$(last)|$(exists "$T/applied")"

fresh; step noisy 'echo warn; echo warn >&2; true' false
check "noisy but passing check → ✅" "✅ noisy" "$(last)"

fresh; step fix "[ -f $T/f ]" "touch $T/f"
check "check fails, apply fixes it → 🔧" "🔧 fix|" "$(last)|$FAIL"

fresh; step nofix false true 'fill in X'
check "still failing after apply → ❌ + hint, FAIL=1" "❌ nofix — fill in X|1" "$(last)|$FAIL"

fresh; step bad false false
check "apply fails → ❌, no hint" "❌ bad|1" "$(last)|$FAIL"

fresh; CHECK=1; step chk "[ -f $T/g ]" "touch $T/g"
check "--check: ❌, apply not run" "❌ chk|no" "$(last)|$(exists "$T/g")"

fresh; step a true false; step b false false
check "rows accumulate one per line" "2" "$(printf '%s' "$SUMMARY" | wc -l | tr -d ' ')"

# --- helpers (fake repo at $T/repo, fake HOME at $T/home)
fresh; mkdir -p "$T/repo/link" "$T/repo/dotconfig/bar" "$T/home/.config"
touch "$T/repo/link/foo.symlink"
(cd "$T/repo" && HOME=$T/home linked); check "linked: nothing linked → 1" 1 $?
ln -s "$T/repo/link/foo.symlink" "$T/home/.foo"
(cd "$T/repo" && HOME=$T/home linked); check "linked: dotconfig dir unlinked → 1" 1 $?
ln -s "$T/repo/dotconfig/bar" "$T/home/.config/bar"
(cd "$T/repo" && HOME=$T/home linked); check "linked: all linked → 0" 0 $?

fresh; P=$T/home/.config/tmux; mkdir -p "$P/plugins/tpm"
(HOME=$T/home plugins_ok); check "plugins: no tmux.conf → 1" 1 $?
printf "%s\n" "set -g @plugin 'tmux-plugins/tpm'" "set -g @plugin 'catppuccin/tmux#v2.3.0'" > "$P/tmux.conf"
(HOME=$T/home plugins_ok); check "plugins: catppuccin missing → 1" 1 $?
mkdir "$P/plugins/tmux"
(HOME=$T/home plugins_ok); check "plugins: all present → 0" 0 $?

fresh; L=$T/home/.local/share/nvim/lazy; mkdir -p "$T/home/.config/nvim" "$L/a"
(HOME=$T/home nvim_ok); check "nvim: no lockfile → 1" 1 $?
printf '{"a": {}, "b": {}}\n' > "$T/home/.config/nvim/lazy-lock.json"
(HOME=$T/home nvim_ok); check "nvim: lockfile but lazy.nvim not installed → 1" 1 $?
mkdir "$L/lazy.nvim"
# lazy keeps lock entries for disabled plugins after `sync` cleans their dirs;
# such an entry ("b" here) must not make the row ❌ forever.
(HOME=$T/home nvim_ok); check "nvim: lock entry without a dir (disabled plugin) → 0" 0 $?

# brew_env must not reorder an existing PATH: it would hide e.g. nvm's npm
# behind Homebrew's and make the Brewfile's npm entries look uninstalled.
fresh; mkdir "$T/bin"; printf '#!/bin/sh\n' > "$T/bin/brew"; chmod +x "$T/bin/brew"
check "brew_env: brew on PATH → PATH untouched" "$T/bin:/usr/bin:/bin" "$(PATH=$T/bin:/usr/bin:/bin; brew_env; echo "$PATH")"
check "brew_env: no brew on PATH → Homebrew prepended" "/opt/homebrew/bin" "$(PATH=/usr/bin:/bin; brew_env; echo "${PATH%%:*}")"

# --- CLI (runs the script; both cases exit before any step)
out=$(bash "$root/bin/bootstrap" --chek 2>&1); check "bad flag → exit 2" 2 $?
check "bad flag → usage" "usage: bin/bootstrap [--check]" "$out"
fresh; out=$(HOME=$T/home bash "$root/bin/bootstrap" --check 2>&1); check "repo not at ~/.dotfiles → exit 1" 1 $?
check "repo not at ~/.dotfiles → message" "bootstrap: needs macOS and the repo at ~/.dotfiles" "$out"

exit $((fails > 0))
