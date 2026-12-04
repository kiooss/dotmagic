# DOTMAGIC

```sh
 _    _                           _       _    __ _ _
| | _(_) ___   ___  ___ ___    __| | ___ | |_ / _(_) | ___  ___
| |/ / |/ _ \ / _ \/ __/ __|  / _` |/ _ \| __| |_| | |/ _ \/ __|
|   <| | (_) | (_) \__ \__ \ | (_| | (_) | |_|  _| | |  __/\__ \
|_|\_\_|\___/ \___/|___/___/  \__,_|\___/ \__|_| |_|_|\___||___/
```

> My personal dotfiles for macOS.

Editor is [Neovim](https://neovim.io), shell is zsh + [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh),
multiplexer is [tmux](https://github.com/tmux/tmux). Terminal is [Ghostty](https://ghostty.org)
or [kitty](https://sw.kovidgoyal.net/kitty/).

There is no build step — deploy is a symlink farm into `$HOME` plus a
Homebrew install pass.

## Install

```sh
git clone https://github.com/kiooss/dotmagic.git ~/.dotfiles
cd ~/.dotfiles
brew bundle --file=Brewfile   # macOS packages, incl. zsh plugins + powerlevel10k
chmod go-w "$(brew --prefix)/share"  # else compinit rejects zsh-completions as insecure
bin/dotlink sync              # symlink configs into $HOME and ~/.config
# Hammerspoon reads ~/.config/hammerspoon instead of ~/.hammerspoon (restart it after)
defaults write org.hammerspoon.Hammerspoon MJConfigFile "~/.config/hammerspoon/init.lua"
```

Language toolchains (rbenv, pyenv, oh-my-zsh) are not auto-installed — install
them as needed; `rbenv`/`ruby-build` are already in the `Brewfile`.

## Upgrade

```sh
cd ~/.dotfiles
git pull --rebase --autostash origin master
```

The `upgrade_dotfiles` zsh function (from `dotconfig/zsh/lib/functions.zsh`)
runs this for you. Third-party zsh plugins, the powerlevel10k theme and
`git-when-merged` are Homebrew formulae, so `brew upgrade` updates them.

## Linking

`bin/dotlink` is the symlink engine:

- `dotlink sync [--force]` — link all configs into `$HOME` and `~/.config`
- `dotlink add <tool>` — adopt an existing `~/.config/<tool>/` into `dotconfig/`
- `dotlink unlink <tool>` — move it back out

## License

[MIT](LICENSE)
