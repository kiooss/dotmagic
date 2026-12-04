# Completion styles, loaded after oh-my-zsh's lib/completion.zsh. zstyle picks
# the most specific matching pattern, not the last one set, so a line here only
# replaces an oh-my-zsh style when the pattern string is identical. Example:
# its ':completion:*:*:*:*:*' menu select beats ':completion:*' menu below.

zstyle ':completion:*' verbose yes

zstyle ':completion:*:descriptions' format '%F{yellow}🌟%f%F{green}%d%f'
zstyle ':completion:*:messages' format '%F{yellow}✨%f%F{green}%d%f'
zstyle ':completion:*:warnings' format ' %F{red}-- 😵 no matches found --%f'

# Group matches under their description headers.
zstyle ':completion:*' group-name ''

zstyle ':completion:*' menu select
zstyle ':completion:*:*:default' force-list always
zstyle ':completion:*' select-prompt '%SSelect:  lines: %L  matches: %M  [%p]'

# Paths: treat a//b as a/b.
zstyle ':completion:*' squeeze-slashes 'yes'

zstyle ':completion:*:options' list-colors '=^(-- *)=34'

zstyle ':completion:*:*:scp:*' file-sort modification
