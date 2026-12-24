# Dotfiles

Optimized dotfiles focused on zsh/nvim startup speed while maintaining functionality.

### No install instructions - patch it together as needed

`brew bundle --no-upgrade` installs the tools these configs use. Terminal is Ghostty, with an Alacritty config that looks the same.

### Private settings

Anything private (API keys, work-only config) goes in `~/.config/zsh/.zsh_local`, which `.zshrc` sources and `.gitignore` keeps out of this repo.

![demo](assets/demo.png)
![c-demo](assets/c-demo.png)