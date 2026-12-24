# zsh reads this file from the home folder first. It points zsh at ~/.config/zsh for the rest.
export ZDOTDIR="$HOME/.config/zsh"
[[ -r "$HOME/.cargo/env" ]] && . "$HOME/.cargo/env"
