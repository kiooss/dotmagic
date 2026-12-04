# Completion styles, loaded after oh-my-zsh's lib/completion.zsh. zstyle picks
# the most specific matching pattern, not the last one set, so a line here only
# replaces an oh-my-zsh style when the pattern string is identical. Example:
# its ':completion:*:*:*:*:*' menu select beats ':completion:*' menu below.

zstyle ':completion:*' verbose yes

zstyle ':completion:*:descriptions' format '%F{yellow}🌟%f%F{green}%d%f'
zstyle ':completion:*:messages' format '%F{yellow}✨%f%F{green}%d%f'
zstyle ':completion:*:warnings' format ' %F{red}-- 😵 no matches found --%f'
zstyle ':completion:*:corrections' format '%F{yellow}🔧%f%F{red}%d (errors: %e)%f'

# Group matches under their description headers.
zstyle ':completion:*' group-name ''

zstyle ':completion:*' menu select
zstyle ':completion:*:*:default' force-list always
zstyle ':completion:*' select-prompt '%SSelect:  lines: %L  matches: %M  [%p]'

# Completers. Each one runs every matcher-list entry (oh-my-zsh's substring
# match included) before the next starts, so the correctors only fire on a
# real typo. _ignored comes first so ignored matches return before guesses.
# _correct fixes the whole word (gti -> git); _approximate then treats it as a
# prefix (gti-cl -> git-clang-format). Allow one error per three characters.
zstyle ':completion:*' completer _complete _ignored _correct _approximate
# _ignored re-runs whatever its own completer style lists, with ignoring off.
# ':completion:*' above matches it too, so pin it to _complete; otherwise it
# re-runs the correctors unfiltered and gti<Tab> offers _tidy.
zstyle ':completion:*:ignored:*' completer _complete
zstyle -e ':completion:*:(correct|approximate):*' max-errors \
  'reply=($(( ($#PREFIX + $#SUFFIX) / 3 )) numeric)'

# Command names: hide completion functions (_git, ...) and hook functions.
# Typing a leading _ still reaches them through _ignored.
zstyle ':completion:*:functions' ignored-patterns '(_*|pre(cmd|exec))'
# Rescan $PATH on each completion, so fresh installs complete without hash -r.
zstyle ':completion:*' rehash true

# Paths: treat a//b as a/b, and list directories as their own group first.
zstyle ':completion:*' squeeze-slashes 'yes'
zstyle ':completion:*' list-dirs-first true
# Skip the current directory for cd ../<Tab>, and words already on the line.
zstyle ':completion:*:cd:*' ignore-parents parent pwd
zstyle ':completion:*:(rm|mv|cp|diff|kill):*' ignore-line other

# man: one group per section, inserted as `man 3 printf`. (The `suffix` value
# gives printf.3, which macOS man rejects.)
zstyle ':completion:*:manuals' separate-sections true
zstyle ':completion:*:manuals.*' insert-sections true

zstyle ':completion:*:options' list-colors '=^(-- *)=34'

zstyle ':completion:*:*:scp:*' file-sort modification

# ^X^F (as in Vim): complete the current word as a path, whatever the command
# expects. Text up to the last = or : stays as a prefix (--bar=/x, -v /a:/x),
# so this covers --opt=PATH without magic_equal_subst. Tab is unchanged.
_complete_path() {
  # After = or :, ~ would reach the program unexpanded, so spell out $HOME.
  if compset -P '*[=:]' && [[ $PREFIX == '~' || $PREFIX == '~/'* ]]; then
    PREFIX=$HOME${PREFIX#\~}
  fi
  _files
}
zle -C complete-path complete-word _generic
zstyle ':completion:complete-path:*' completer _complete_path
bindkey '^X^F' complete-path
