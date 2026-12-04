# Settings for third-party plugins: the Homebrew-installed ones sourced in
# .zshrc, plus oh-my-zsh tweaks. lib/*.zsh runs after all of them have loaded,
# so the variables below already exist (ZSH_HIGHLIGHT_STYLES is an assoc array).

# zsh-autosuggestions {{{
# No suggestions once the buffer passes 20 chars (keeps big pastes snappy).
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#00fa9a,bold,underline"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# }}}

# zsh-syntax-highlighting {{{
# Colors: zsh only knows the 8 basic names, 0-255, or #RRGGBB; any other name
# (e.g. "lightgreen") silently falls back to the default color.
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets cursor)
ZSH_HIGHLIGHT_STYLES[cursor]='bold'

ZSH_HIGHLIGHT_STYLES[alias]='fg=#55e1e6,bold'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[command]='fg=yellow,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=10,bold'      # bright green
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=12,bold'  # bright blue
# }}}

# oh-my-zsh {{{
# The composer plugin defines `alias c=composer`, which would shadow the
# autoloaded c() from functions/.
unalias c 2>/dev/null

# bracketed-paste-magic replays each pasted char through self-insert, which
# plugins (zsh-autosuggestions) wrap; only use the builtin .self-* widgets so
# pasting stays fast.
zstyle ':bracketed-paste-magic' active-widgets '.self-*'
# }}}
