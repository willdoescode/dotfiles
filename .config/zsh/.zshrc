#!/usr/bin/env zsh

# Startup profiling: run `ZSH_PROFILE=1 zsh -i -c exit` to see what takes time,
# or `zbench` to time 10 full login shells.
[[ -n $ZSH_PROFILE ]] && zmodload zsh/zprof

###############################################################################
#                          INSTANT PROMPT (keep at top)                       #
###############################################################################
# Powerlevel10k instant prompt. Code that needs console input (password
# prompts, [y/n] confirmations) must go above this block; everything else below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

###############################################################################
#                              PATH CONFIGURATION                             #
###############################################################################
# These two are used in the path list below, so they have to be set first
export PNPM_HOME="$HOME/Library/pnpm"
export PYENV_ROOT="$HOME/.pyenv"

typeset -U PATH path fpath   # keep entries unique
path=(
  $PYENV_ROOT/shims        # pyenv's python/pip, active without running pyenv first
  $PYENV_ROOT/bin
  $HOME/.local/bin
  $HOME/.cargo/bin
  $HOME/.ghcup/bin
  $HOME/.cabal/bin
  /opt/homebrew/bin
  /opt/homebrew/sbin
  /usr/local/bin
  $HOME/.npm/bin
  $HOME/.poetry/bin
  $PNPM_HOME
  /usr/bin
  /bin
  /usr/sbin
  /sbin
  $path
)
path=($^path(N-/))           # drop directories that don't exist
export PATH

###############################################################################
#                            ENVIRONMENT VARIABLES                            #
###############################################################################
# Essential environment variables grouped together
export EDITOR='nvim'
export VISUAL='nvim'
export GPG_TTY=$TTY  # $(tty) breaks under p10k instant prompt

# FZF configuration. fd lists the files, so .gitignore is respected and dotfiles show up.
# Previews are set per shortcut: a global file preview prints bat errors in every picker
# that isn't listing files (branches, processes, folders). --force-colorization keeps the
# line numbers, which bat 0.27+ drops when its output isn't going straight to a terminal.
export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border'
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git --exclude node_modules'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_CTRL_T_OPTS="--preview 'bat --force-colorization --style=numbers --line-range=:300 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git --exclude node_modules'
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always {}'"

# BAT configuration
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export BAT_PAGER="less -RF"
export BAT_STYLE="numbers,changes,header"

# EZA configuration
export EZA_COLORS="di=34:ex=31:ur=33:uw=31:ux=32:ue=32:gr=33:gw=31:gx=32:tr=33:tw=31:tx=32"

###############################################################################
#                               HISTORY CONFIG                                #
###############################################################################
HISTFILE="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"
# Only runs mkdir the first time; zsh creates the file itself with 0600 permissions
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
# Fallback to standard location if directory has issues
[[ -w ${HISTFILE:h} ]] || HISTFILE="$HOME/.zsh_history"
HISTSIZE=1000000
SAVEHIST=1000000

# History options consolidated
setopt BANG_HIST                # Enable ! history expansion
setopt EXTENDED_HISTORY         # Save timestamp and duration
# Using APPEND_HISTORY instead of INC_APPEND_HISTORY for more reliability
setopt APPEND_HISTORY           # Append to history file
unsetopt INC_APPEND_HISTORY     # Turn off incremental append
setopt SHARE_HISTORY            # Share history between sessions
setopt HIST_EXPIRE_DUPS_FIRST   # Remove duplicates first when trimming
setopt HIST_IGNORE_DUPS         # Don't save immediate duplicates
setopt HIST_IGNORE_ALL_DUPS     # Remove older duplicate entries
setopt HIST_FIND_NO_DUPS        # Don't show duplicates in search
setopt HIST_IGNORE_SPACE        # Don't save commands starting with space
setopt HIST_SAVE_NO_DUPS        # Don't write duplicate entries
setopt HIST_REDUCE_BLANKS       # Remove extra blanks
setopt HIST_VERIFY              # Show command before executing from history

###############################################################################
#                            DIRECTORY NAVIGATION                             #
###############################################################################
# Enhanced directory movement settings
setopt AUTO_CD                  # Type directory name to cd into it
setopt AUTO_PUSHD               # Push directories to stack
setopt PUSHD_IGNORE_DUPS        # No duplicates in dir stack
setopt PUSHD_MINUS              # Use +/- to navigate stack

###############################################################################
#                              PLUGIN MANAGER                                 #
###############################################################################
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d $ZINIT_HOME ]]; then
  mkdir -p "${ZINIT_HOME:h}"
  git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "${ZINIT_HOME}/zinit.zsh"

# Every plugin below loads in Turbo mode, right after the first prompt appears.
# compinit runs once, in the COMPLETION SYSTEM section, not here.

# fzf-tab turns the Tab menu into an fzf list. It has to load after compinit and before
# the plugins below it, which wrap the Tab key.
# Then syntax highlighting, autosuggestions and extra completions.
zinit wait lucid light-mode for \
    Aloxaf/fzf-tab \
    zdharma-continuum/fast-syntax-highlighting \
  atload"_zsh_autosuggest_start" \
    zsh-users/zsh-autosuggestions \
  zsh-users/zsh-completions

# Git integration plugins - loaded on demand
# atload re-applies our git aliases, since the OMZ plugin loads later and redefines gc/gf/gpr/gpu
zinit wait lucid for \
  OMZ::lib/git.zsh \
  atload"_my_git_aliases" \
    OMZ::plugins/git/git.plugin.zsh

# Useful extras. zoxide (EXTERNAL TOOLS below) provides `z`, and atuin owns the
# Up arrow, so zsh-z and zsh-history-substring-search are no longer loaded.
zinit wait lucid light-mode for \
  hlissner/zsh-autopair \
  MichaelAquilina/zsh-you-should-use

###############################################################################
#                            AUTOSUGGESTIONS                                  #
###############################################################################
# Plain shell variables: only the plugin reads them, child processes don't need them
ZSH_AUTOSUGGEST_USE_ASYNC=true
ZSH_AUTOSUGGEST_MANUAL_REBIND=true
ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=200   # long pastes only; at 20, suggestions stopped mid-command
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

###############################################################################
#                           COMPLETION SYSTEM                                 #
###############################################################################
# Extra completion sources have to be on fpath before compinit runs
fpath=(
  $HOME/.local/share/zinit/plugins/zsh-users---zsh-completions/src
  /opt/homebrew/share/zsh/site-functions    # completions for Homebrew-installed tools
  $fpath
)

# One completion cache for everything
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

# Run the full compinit check (and rebuild the dump) at most once a day.
# Every other startup loads the saved dump with -C, which skips the slow scan.
autoload -Uz compinit
() {
  local dump=${ZDOTDIR:-$HOME}/.zcompdump
  local -a stale=($dump(N.mh+24))      # non-empty when the dump is over a day old
  if [[ -s $dump && -z $stale ]]; then
    compinit -C -d $dump
  else
    compinit -d $dump
    touch $dump                        # compinit leaves an unchanged dump's date alone
  fi
  # Byte-compile the dump so it loads faster (only after it changes)
  if [[ ! $dump.zwc -nt $dump ]]; then
    zcompile $dump.$$.zwc $dump && command mv -f -- $dump.$$.zwc $dump.zwc
  fi
}
zinit cdreplay -q   # replay any compdef calls zinit captured before compinit

# Completion style settings - consolidated
zstyle ':completion:*' accept-exact '*(N)'
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,command'
zstyle ':completion:*' menu no                 # fzf-tab draws the menu instead
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*' list-colors 'di=34' 'ex=31' 'ln=36'   # same colors as eza
zstyle ':completion:*:git-checkout:*' sort false             # keep newest branches first
_comp_options+=(globdots)

# fzf-tab: preview folders for cd, and files for anything that opens them
zstyle ':fzf-tab:*' switch-group '<' '>'       # < and > move between groups
zstyle ':fzf-tab:complete:(cd|z|j|ls|eza):*' fzf-preview 'eza -1 --color=always $realpath'
zstyle ':fzf-tab:complete:(nvim|vim|vi|bat|cat|less):*' fzf-preview \
  '[[ -d $realpath ]] && eza -1 --color=always $realpath || bat --force-colorization --style=numbers --line-range=:200 $realpath'

###############################################################################
#                            KEYBOARD SHORTCUTS                               #
###############################################################################
# Pick emacs keys explicitly. Without this, zsh guesses from $EDITOR: "nvim" contains
# "vi", so any shell that inherits it (a tmux pane, nvim's :terminal, typing `zsh`)
# starts in vi mode while the first one doesn't. Prefer vi keys? Use `bindkey -v`.
bindkey -e

# Consolidated key bindings for macOS terminals
bindkey "\e[1;3D" backward-word      # Alt + Left
bindkey "\e[1;3C" forward-word       # Alt + Right
bindkey "\e[H"    beginning-of-line  # Home
bindkey "\e[F"    end-of-line        # End
bindkey "\e[3~"   delete-char        # Delete
bindkey "^?"      backward-delete-char    # Backspace
# Up belongs to atuin. Only bind it here when atuin isn't installed: atuin binds its keys
# once per shell, so binding Up on every pass would take it away again after `reload`.
(( $+commands[atuin] )) || bindkey "^[[A" history-beginning-search-backward # Up arrow
bindkey "^[[B"    history-beginning-search-forward  # Down arrow
bindkey "^U"      kill-whole-line      # Ctrl + U
bindkey "^K"      kill-line            # Ctrl + K
bindkey "^W"      backward-kill-word   # Ctrl + W
bindkey "^A"      beginning-of-line    # Ctrl + A
bindkey "^E"      end-of-line         # Ctrl + E

###############################################################################
#                               FUNCTIONS                                     #
###############################################################################
# Security option - automatic logout after inactivity
# Set TMOUT to 0 to disable
TMOUT=0  # Disable auto logout

# Consolidated utility functions

# Create directory and cd into it
mcdir() { mkdir -p -- "$@" && cd -- "${@[-1]}" }

# Pyenv: its Pythons are already on PATH (shims, above). This only adds completions and
# `pyenv shell`, which need the slower init, the first time you type pyenv.
pyenv() {
  unfunction pyenv
  eval "$(command pyenv init -)"
  pyenv "$@"
}

# Fast file search with fd
f() { fd --color always "$@" }

# Fast content search with ripgrep
r() { rg --color always --smart-case --line-number "$@" }

# Quick directory jumping with zoxide. An alias, so it works whether zoxide
# defines `z` as a function (current versions) or an alias (older ones).
alias j='z'

# Fuzzy file opening. Esc cancels instead of opening an empty file; Tab picks several.
fo() {
  local -a files
  files=(${(f)"$(fd --type f --hidden --exclude .git --exclude node_modules |
    fzf --multi --preview 'bat --force-colorization --style=numbers --line-range=:300 {}')"})
  (( $#files )) && ${EDITOR:-nvim} -- $files
}

# Quick note taking
note() {
  echo "$(date '+%Y-%m-%d %H:%M:%S'): $*" >> ~/notes.md
}

# Quick timer
timer() {
  local time=$1
  shift
  sleep $time && terminal-notifier -message "${*:-Timer is done!}"
}

# Preview function using bat
preview() {
  fzf --preview 'bat --force-colorization --style=numbers --line-range=:500 {}' --preview-window=right:60%
}

# Measure shell startup: average of 10 full login shells
zbench() {
  zmodload zsh/datetime
  local i start=$EPOCHREALTIME
  for i in {1..10}; do zsh -lic exit; done
  printf '%.0f ms per shell\n' $(( (EPOCHREALTIME - start) * 100 ))
}

# Extract information from various file types
extract() {
  if [[ -f $1 ]]; then
    case $1 in
      *.tar.bz2)   tar xjf $1     ;;
      *.tar.gz)    tar xzf $1     ;;
      *.bz2)       bunzip2 $1     ;;
      *.rar)       unrar e $1     ;;
      *.gz)        gunzip $1      ;;
      *.tar)       tar xf $1      ;;
      *.tbz2)      tar xjf $1     ;;
      *.tgz)       tar xzf $1     ;;
      *.zip)       unzip $1       ;;
      *.Z)         uncompress $1  ;;
      *.7z)        7z x $1        ;;
      *)           echo "'$1' cannot be extracted via extract()" ;;
    esac
  else
    echo "'$1' is not a valid file"
  fi
}

###############################################################################
#                                 ALIASES                                     #
###############################################################################
# Organized by category for better readability

# General shortcuts
alias c='clear'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias :q='exit'
alias h='help'

# Editor aliases
alias :o='nvim'
alias :e='vim'
alias vim='nvim'
alias vi='nvim'

# Safety aliases
alias rm='trash'  # Safer alternative to rm

# Git shortcuts (in a function so they can be re-applied after the OMZ git plugin)
_my_git_aliases() {
  alias g='git'
  alias ga='git add'
  alias gc='git commit -S'        # Signed commits
  alias gp='git push'
  alias gpu='git pull'
  alias gs='git status -sb'       # Short status
  alias gd='git diff'
  alias gpr='gh pr create'        # Create PR
  alias gf='gh repo fork'         # Fork repo
  alias lg='lazygit'              # Full-screen git: stage lines, rebase, browse history
}
_my_git_aliases

# File listing - consolidated
_eza_flags='--group-directories-first --color=always --color-scale size --git -l --time-style=long-iso --group --header --binary --classify --color-scale-mode=gradient'
alias ls="eza -aa $_eza_flags"
alias ll='ls'
# Not `ls --tree`: eza refuses to combine --tree with -aa (which adds . and ..)
alias lt="eza -a --tree --ignore-glob='.git|node_modules' $_eza_flags"
unset _eza_flags

# Bat aliases
alias cat='bat --paging=never'              # Replace cat with bat
alias less='bat --paging=always'            # Use bat instead of less
alias bathelp='bat --plain --language=help' # Special help viewing
alias batdiff='git diff --name-only --relative | xargs bat --diff'  # Show git changes

# System maintenance aliases
# doctor goes last and after `;`, because it exits non-zero on any warning
alias brewup='brew update && brew upgrade && brew autoremove && brew cleanup; brew doctor'
alias zshrc='${EDITOR:-vim} ${ZDOTDIR:-$HOME}/.zshrc'  # Edit zshrc quickly
alias reload='source ${ZDOTDIR:-$HOME}/.zshrc'         # Reload zsh config

###############################################################################
#                              HELP FUNCTION                                  #
###############################################################################
# Show command categories and their usage
help() {
    local category=${1}

    print_category() {
        echo "\033[1;34m${1}\033[0m"
        echo "\033[90m${(r:40::-:)}\033[0m"
    }

    # If no category specified, show available categories
    if [[ -z $category ]]; then
        print_category "Available Categories"
        echo "\033[33mfiles\033[0m    - File operations and listings"
        echo "\033[33mgit\033[0m      - Git and GitHub commands"
        echo "\033[33mnav\033[0m      - Directory navigation"
        echo "\033[33msearch\033[0m   - File and content search tools"
        echo "\033[33mutils\033[0m    - Utility functions"
        echo
        echo "Usage: \033[32mhelp\033[0m \033[33m<category>\033[0m"
        return
    fi

    case $category in
        "files")
            print_category "File Operations"
            echo "\033[33mls\033[0m               - Enhanced file listing with git status"
            echo "\033[33mll\033[0m               - Same as ls"
            echo "\033[33mlt\033[0m               - Tree view of directory"
            echo "\033[33mcat\033[0m              - Better cat with syntax highlighting"
            echo "\033[33mless\033[0m             - Enhanced file viewer"
            echo "\033[33mbathelp\033[0m          - Show help pages with highlighting"
            echo "\033[33mbatdiff\033[0m          - Show git changes with syntax highlighting"
            echo "\033[33mpreview\033[0m          - Preview files with fzf and bat"
            ;;
        "git")
            print_category "Git Commands"
            echo "\033[33mga\033[0m               - git add"
            echo "\033[33mgc\033[0m               - git commit (signed)"
            echo "\033[33mgp\033[0m               - git push"
            echo "\033[33mgpu\033[0m              - git pull"
            echo "\033[33mgs\033[0m               - git status (short format)"
            echo "\033[33mgd\033[0m               - git diff"
            echo "\033[33mgpr\033[0m              - Create pull request"
            echo "\033[33mgf\033[0m               - Fork repository"
            echo "\033[33mlg\033[0m               - lazygit, a full-screen git interface"
            ;;
        "nav")
            print_category "Navigation"
            echo "\033[33mmcdir\033[0m            - Create directory and cd into it"
            echo "\033[33mj\033[0m                - Jump to frequently used directory"
            echo "\033[33m..\033[0m               - Go up one directory"
            echo "\033[33m...\033[0m              - Go up two directories"
            echo "\033[33m....\033[0m             - Go up three directories"
            ;;
        "search")
            print_category "Search Tools"
            echo "\033[33mf\033[0m                - Fast file search (fd)"
            echo "\033[33mr\033[0m                - Fast content search (ripgrep)"
            echo "\033[33mfo\033[0m               - Fuzzy find and open files (Tab marks several)"
            echo "\033[33mCtrl-T\033[0m           - Insert a file into the command you're typing"
            echo "\033[33mAlt-C\033[0m            - Jump to a folder"
            echo "\033[33m**<Tab>\033[0m          - Fuzzy-complete a path in any command"
            ;;
        "utils")
            print_category "Utilities"
            echo "\033[33mnote\033[0m             - Quick note taking (saves to ~/notes.md)"
            echo "\033[33mtimer\033[0m            - Set countdown timer with notification"
            echo "\033[33mpreview\033[0m          - Preview files with syntax highlighting"
            echo "\033[33mzbench\033[0m           - Time shell startup (average of 10)"
            ;;
    esac
}

###############################################################################
#                            EXTERNAL TOOLS                                   #
###############################################################################
# Load theme (p10k), downloading it the first time like zinit above
[[ -d ~/powerlevel10k ]] || git clone --depth 1 https://github.com/romkatv/powerlevel10k.git ~/powerlevel10k
source ~/powerlevel10k/powerlevel10k.zsh-theme
# Prompt config. A p10k config file starts by resetting every POWERLEVEL9K_*
# option, so only one file ever takes effect: ours, or ~/.p10k.zsh as a fallback.
if [[ -r ${ZDOTDIR:-$HOME}/.p10k.zsh ]]; then
  source ${ZDOTDIR:-$HOME}/.p10k.zsh
elif [[ -r ~/.p10k.zsh ]]; then
  source ~/.p10k.zsh
fi

# fzf, zoxide and atuin: source a saved copy of their init output instead of
# launching all three on every startup. The copy rebuilds itself when a
# tool is upgraded or reinstalled. To force a rebuild: rm -rf ~/.cache/zsh/init
_cached_init() {
  local bin=${commands[$1]:A} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh/init/$1.zsh header=
  [[ -n $bin ]] || return 1
  [[ -r $cache ]] && read -r header < $cache
  if [[ $header != "# $bin" || $bin -nt $cache ]]; then
    [[ -d ${cache:h} ]] || mkdir -p ${cache:h}
    if ! { print -r -- "# $bin" && command "$@" } >| $cache.$$; then
      command rm -f -- $cache.$$
      return 1
    fi
    command mv -f -- $cache.$$ $cache
  fi
  # Byte-compile the copy as well, so zsh doesn't re-parse it in every new shell
  if [[ ! $cache.zwc -nt $cache ]]; then
    zcompile -U $cache.$$.zwc $cache && command mv -f -- $cache.$$.zwc $cache.zwc
  fi
  REPLY=$cache
}

# Only initialize once, so `reload` doesn't stack duplicate hooks
if [[ -z $__TOOLS_INITIALIZED ]]; then
  # Ctrl-T: insert a file, Alt-C: cd into a folder, `**<Tab>`: fuzzy-complete a path.
  # Loads before atuin, which then takes over Ctrl-R. Skipped when there's no terminal
  # (apps that run `zsh -i` to read your environment), because fzf prints errors there.
  [[ -n $TTY ]] && _cached_init fzf --zsh && source $REPLY
  _cached_init zoxide init zsh && source $REPLY
  _cached_init atuin init zsh && source $REPLY
  __TOOLS_INITIALIZED=1
fi
unfunction _cached_init

###############################################################################
#                         PRIVATE / LOCAL SETTINGS                            #
###############################################################################
# Work-only settings, API keys and anything else private go in .zsh_local next
# to this file. The dotfiles repo ignores it, so none of it gets published.
[[ -r ${ZDOTDIR:-$HOME}/.zsh_local ]] && source ${ZDOTDIR:-$HOME}/.zsh_local

###############################################################################
#                              FINAL TOUCHES                                  #
###############################################################################
# Byte-compile this file after edits so the next shell parses it faster.
# -U keeps aliases out of the compiled copy, matching how zsh reads the plain file.
() {
  local rc=${ZDOTDIR:-$HOME}/.zshrc
  if [[ -f $rc && ! $rc.zwc -nt $rc ]]; then
    zcompile -U $rc
  fi
}

# Print the startup profile when ZSH_PROFILE is set (see top of file)
if [[ -n $ZSH_PROFILE ]]; then
  zprof
fi
