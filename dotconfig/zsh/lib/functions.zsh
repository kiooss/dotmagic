function upgrade_dotfiles() {
  git -C "$DOTFILES" pull --rebase --autostash origin master
}

function link_dotfiles() {
  env DOTFILES=$DOTFILES bash $DOTFILES/bin/dotlink sync $@
}
