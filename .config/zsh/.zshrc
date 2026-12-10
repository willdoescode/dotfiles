#!/usr/bin/env zsh

###############################################################################
#                          PERFORMANCE OPTIMIZATION                           #
###############################################################################
# Enable Powerlevel10k instant prompt (must stay at top of zshrc)
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Suppress warnings from instant prompt
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Critical startup optimizations
skip_global_compinit=1         # Skip global compinit
DISABLE_MAGIC_FUNCTIONS=true   # Disable zsh magic functions
ZSH_DISABLE_COMPFIX=true       # Disable completion fixing
CASE_SENSITIVE="false"         # Case-insensitive completion
HYPHEN_INSENSITIVE="true"      # Treat - and _ as same in completion
DISABLE_AUTO_UPDATE="true"     # Disable auto-updates for faster startup
COMPLETION_WAITING_DOTS="true" # Show dots during completion

# Additional performance tuning
DISABLE_UPDATE_PROMPT=true    # Disable update prompts

###############################################################################
#                              PATH CONFIGURATION                             #
###############################################################################
# Fast path setup with deduplication
typeset -U PATH path
path=(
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
export PATH

###############################################################################
#                            ENVIRONMENT VARIABLES                            #
###############################################################################
# Essential environment variables grouped together
export EDITOR='nvim'
export VISUAL='nvim'
export GPG_TTY=$TTY  # $(tty) breaks under p10k instant prompt

# PNPM configuration
export PNPM_HOME="/Users/willlane/Library/pnpm"

# FZF configuration
export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --preview 'bat --color=always {}'"

# BAT configuration
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export BAT_PAGER="less -RF"
export BAT_STYLE="numbers,changes,header"

# EZA configuration
export EZA_COLORS="di=34:ex=31:ur=33:uw=31:ux=32:ue=32:gr=33:gw=31:gx=32:tr=33:tw=31:tx=32"

# Pyenv configuration
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && path=($PYENV_ROOT/bin $path)

###############################################################################
#                               HISTORY CONFIG                                #
###############################################################################
# Optimized history configuration for better search and navigation
# Create history directory if it doesn't exist
mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/zsh"
HISTFILE="${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"
# Fallback to standard location if directory has issues
[[ -w "${HISTFILE:h}" ]] || HISTFILE="$HOME/.zsh_history"
# Fix permissions if needed
[[ -f "$HISTFILE" ]] && chmod 600 "$HISTFILE"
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
# Fast zinit setup - load only once if not already loaded
ZINIT_HOME="${XDG_DATA_HOME:-${HOME}/.local/share}/zinit/zinit.git"
if [[ ! -d $ZINIT_HOME ]]; then 
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone --depth 1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi

# Create zinit completion directory
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zinit/completions"

source "${ZINIT_HOME}/zinit.zsh"

# Consolidated plugin loading with dependencies
# Syntax highlighting and autosuggestions
zinit wait lucid light-mode for \
  atinit"zicompinit; zicdreplay" \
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

# Directory jumping and useful plugins
zinit wait lucid light-mode for \
  agkozak/zsh-z \
  hlissner/zsh-autopair \
  zsh-users/zsh-history-substring-search \
  MichaelAquilina/zsh-you-should-use

###############################################################################
#                            AUTOSUGGESTIONS                                  #
###############################################################################
# Optimized autosuggestion settings
export ZSH_AUTOSUGGEST_USE_ASYNC=true
export ZSH_AUTOSUGGEST_MANUAL_REBIND=true
export ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=20
export ZSH_AUTOSUGGEST_STRATEGY=(history completion)

###############################################################################
#                           COMPLETION SYSTEM                                 #
###############################################################################
# Enable caching for faster completions
zstyle ':completion::complete:*' use-cache on
zstyle ':completion::complete:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"
# Optimized completion setup with lazy loading
fpath=($HOME/.local/share/zinit/plugins/zsh-users---zsh-completions/src $fpath)

# Fast completion initialization - only rebuild when needed
autoload -Uz compinit
if [[ -n ${ZDOTDIR}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

# Completion style settings - consolidated
zstyle ':completion:*' accept-exact '*(N)'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path ~/.zsh/cache
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'
zstyle ':completion:*' menu select
_comp_options+=(globdots)

###############################################################################
#                            KEYBOARD SHORTCUTS                               #
###############################################################################
# Consolidated key bindings for macOS/Alacritty
bindkey "\e[1;3D" backward-word      # Alt + Left
bindkey "\e[1;3C" forward-word       # Alt + Right
bindkey "\e[H"    beginning-of-line  # Home
bindkey "\e[F"    end-of-line        # End
bindkey "\e[3~"   delete-char        # Delete
bindkey "^?"      backward-delete-char    # Backspace
bindkey "^[[A"    history-beginning-search-backward # Up arrow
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
mcdir() { mkdir -p "$@" && cd "$@" }

# Git with hub integration - lazy loaded
git() {
  unfunction git
  eval "$(hub alias -s)"
  git "$@"
} 

# Pyenv lazy loading
pyenv() {
  unfunction pyenv
  eval "$(command pyenv init -)"
  pyenv "$@"
}

# Fast file search with fd
f() { fd --color always "$@" }

# Fast content search with ripgrep
r() { rg --color always --smart-case --line-number "$@" }

# Quick directory jumping with z (alias for zoxide)
j() { z "$@" }

# Fuzzy file opening
fo() { ${EDITOR:-nvim} "$(fd --type file --hidden --exclude .git --exclude node_modules . | fzf)" }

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
  fzf --preview 'bat --color=always --style=numbers --line-range=:500 {}' --preview-window=right:60%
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
  alias gpr='git pull-request'    # Create PR
  alias gf='git fork'             # Fork repo
}
_my_git_aliases

# File listing - consolidated
alias ls='eza --group-directories-first --color=always --color-scale size -aa --git -l --time-style=long-iso --group --header --binary --classify --color-scale-mode=gradient'
alias ll='ls'
alias lt='ls --tree'

# Bat aliases
alias cat='bat --paging=never'              # Replace cat with bat
alias less='bat --paging=always'            # Use bat instead of less
alias bathelp='bat --plain --language=help' # Special help viewing
alias batdiff='git diff --name-only --relative | xargs bat --diff'  # Show git changes

# System maintenance aliases
alias brewup='brew update && brew upgrade && brew upgrade --cask && brew cleanup && brew doctor && brew autoremove'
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
            echo "\033[33mfo\033[0m               - Fuzzy find and open file"
            ;;
        "utils")
            print_category "Utilities"
            echo "\033[33mnote\033[0m             - Quick note taking (saves to ~/notes.md)"
            echo "\033[33mtimer\033[0m            - Set countdown timer with notification"
            echo "\033[33mpreview\033[0m          - Preview files with syntax highlighting"
            ;;
    esac
}

###############################################################################
#                            EXTERNAL TOOLS                                   #
###############################################################################
# Load theme (p10k) - consolidated config loading
source ~/powerlevel10k/powerlevel10k.zsh-theme
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
[[ ! -f ~/.config/zsh/.p10k.zsh ]] || source ~/.config/zsh/.p10k.zsh

# Initialize external tools - consolidated and deduped
# Only run initializations once
if [[ -z $__TOOLS_INITIALIZED ]]; then
  # Initialize zoxide
  if (( $+commands[zoxide] )); then
    eval "$(zoxide init zsh)"
  fi
  
  # Initialize atuin
  if (( $+commands[atuin] )); then
    eval "$(atuin init zsh)"
  fi
  
  # Mark tools as initialized
  __TOOLS_INITIALIZED=1
fi

# Work-only settings, API keys and anything else private go in .zsh_local next
# to this file. The dotfiles repo ignores it, so none of it gets published.
[[ -r ${ZDOTDIR:-$HOME}/.zsh_local ]] && source ${ZDOTDIR:-$HOME}/.zsh_local

# Final performance tuning
# Determine zshrc location and compile if needed
ACTUAL_ZSHRC="${ZDOTDIR:-$HOME}/.zshrc"
[[ -f "$ACTUAL_ZSHRC" ]] || ACTUAL_ZSHRC="$HOME/.config/zsh/.zshrc"
[[ -f "$ACTUAL_ZSHRC" ]] || ACTUAL_ZSHRC="$0"

if [[ -f "$ACTUAL_ZSHRC" && (! -f "${ACTUAL_ZSHRC}.zwc" || "$ACTUAL_ZSHRC" -nt "${ACTUAL_ZSHRC}.zwc") ]]; then
  zcompile "$ACTUAL_ZSHRC" >/dev/null 2>&1
fi

# Print startup time if zprof is loaded (uncomment to debug startup performance)
# if [[ "$PROFILE_STARTUP" == true ]]; then
#   zprof
# fi
