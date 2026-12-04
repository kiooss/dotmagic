# Completion styles. oh-my-zsh's own lib/completion.zsh sets the base ones
# first; anything here with the same context overrides it.

zstyle ':completion:*' verbose yes

zstyle ':completion:*:descriptions' format '%F{yellow}🌟%f%F{green}%d%f'
zstyle ':completion:*:messages' format '%F{yellow}✨%f%F{green}%d%f'
zstyle ':completion:*:warnings' format ' %F{red}-- 😵 no matches found --%f'

# Group matches under their description headers.
zstyle ':completion:*' group-name ''

zstyle ':completion:*' menu select
zstyle ':completion:*:*:default' force-list always
zstyle ':completion:*' select-prompt '%SSelect:  lines: %L  matches: %M  [%p]'

# Paths: expand each component as far as possible, and treat a//b as a/b.
zstyle ':completion:*' expand 'yes'
zstyle ':completion:*' squeeze-slashes 'yes'

zstyle ':completion:*:options' list-colors '=^(-- *)=34'

zstyle ':completion:*:*:scp:*' file-sort modification
