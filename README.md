# Dotfiles

Optimized dotfiles focused on zsh/nvim startup speed while maintaining functionality.

### No install instructions - patch it together as needed

The repo is laid out like the home folder: `.zshenv` goes in `~`, and everything in `.config` goes in `~/.config`. Plugins and the prompt download themselves the first time you open zsh and Neovim.

`brew bundle --no-upgrade` installs the tools these configs use. Terminal is Ghostty, with an Alacritty config that looks the same.

### Private settings

Anything private (API keys, work-only config) goes in `~/.config/zsh/.zsh_local`, which `.zshrc` sources and `.gitignore` keeps out of this repo.

### Screenshots

`ls` and `lt` (eza):

![ls and lt output, with git status and a file tree](assets/demo.png)

Ctrl-T finds a file and previews it (fzf, fd, bat):

![fzf file picker filtered to zsh, previewing .zshrc](assets/fzf-demo.png)

`gd` shows a git diff (delta):

![Diff of a C file, with line numbers and the changed characters highlighted](assets/diff-demo.png)

Neovim:

![Neovim editing a C file, with changed lines marked in the margin](assets/c-demo.png)
