# Settings for third-party plugins: the Homebrew-installed ones sourced in
# .zshrc, plus oh-my-zsh tweaks. lib/*.zsh runs after those plugins load, but
# .zshrc skips any plugin that isn't installed, so guard what depends on one.

# zsh-autosuggestions {{{
# Plain variables, harmless without the plugin.
# No suggestions once the buffer passes 20 chars (keeps big pastes snappy).
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE="fg=#00fa9a,bold,underline"
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# }}}

# zsh-syntax-highlighting {{{
# ZSH_HIGHLIGHT_STYLES is only an assoc array once the plugin has loaded;
# without it the first [key]= assignment errors and aborts this file.
# Colors: zsh only knows the 8 basic names, 0-255, or #RRGGBB; any other name
# (e.g. "lightgreen") silently falls back to the default color.
if (( ${+ZSH_HIGHLIGHT_VERSION} )); then
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets cursor)
  ZSH_HIGHLIGHT_STYLES[cursor]='bold'

  ZSH_HIGHLIGHT_STYLES[alias]='fg=#55e1e6,bold'
  ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=magenta,bold'
  ZSH_HIGHLIGHT_STYLES[builtin]='fg=blue,bold'
  ZSH_HIGHLIGHT_STYLES[function]='fg=cyan,bold'
  ZSH_HIGHLIGHT_STYLES[command]='fg=yellow,bold'
  ZSH_HIGHLIGHT_STYLES[precommand]='fg=10,bold'      # bright green
  ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=12,bold'  # bright blue
fi
# }}}

# oh-my-zsh {{{
# Plugin aliases that would shadow the autoloaded functions/ of the same name:
# composer defines `c=composer`, git (currently disabled) defines `g=git`.
unalias c 2>/dev/null
unalias g 2>/dev/null

# bracketed-paste-magic replays each pasted char through the active widgets.
# Limiting it to the builtin .self-* keeps pasting fast (zsh-autosuggestions
# wraps self-insert), but it also skips oh-my-zsh's url-quote-magic, so pasted
# URLs are not auto-escaped. Typed ones still are.
zstyle ':bracketed-paste-magic' active-widgets '.self-*'
# }}}
