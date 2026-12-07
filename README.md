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
~/.dotfiles/bin/bootstrap   # re-runnable; --check reports without changing anything
```

It ends with one ✅/🔧/❌ row per step (Homebrew, links, Brewfile, oh-my-zsh,
tmux/nvim plugins, Hammerspoon config path, local files) plus the few manual
steps it can't do. Language toolchains (rbenv, pyenv) are not auto-installed —
install them as needed; `rbenv`/`ruby-build` are already in the `Brewfile`.

## Upgrade

```sh
cd ~/.dotfiles
git pull --rebase --autostash origin master
```

Third-party zsh plugins, the powerlevel10k theme and `git-when-merged` are
Homebrew formulae, so `brew upgrade` updates them.

## Linking

`bin/dotlink` is the symlink engine:

- `dotlink sync [--force]` — link all configs into `$HOME` and `~/.config`
- `dotlink add <tool>` — adopt an existing `~/.config/<tool>/` into `dotconfig/`
- `dotlink unlink <tool>` — move it back out

## License

[MIT](LICENSE)
