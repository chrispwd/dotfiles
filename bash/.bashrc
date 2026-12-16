# If not running interactively, don't do anything
[[ $- != *i* ]] && return

########################## Aliases #####################################

[ -f ~/.alias ] && . ~/.alias

#################### Local utility functions ###########################

_have() { type "$1" > /dev/null 2>&1; }
_source_if() { [[ -r "$1" ]] && source "$1"; }

################### External utility functions #########################

emd () {
  if [[ -n "$1" ]]; then
    eval "emacs --daemon=${1}"
  else
    emacs --daemon
  fi
}

ems () {
  if [[ -n "$1" ]]; then
    if [[ -n "$2" ]]; then
      eval "emacsclient -s $1 $2"
    else
      eval "emacsclient -s $1 ."
    fi
  else
    echo "Error: no daemon specified" && exit 1
  fi
}

######################### Bash options #################################

shopt -s checkwinsize
shopt -s expand_aliases
shopt -s histappend
set -o emacs
export HISTCONTROL=ignoreboth
export COLORTERM=truecolor
export PROMPT_DIRTRIM=3

######################### Prompt #######################################

exit_status() {
  [ "$?" == 0 ] && printf "" || printf " (%s)" "$?"
}

# Function to shorten the path
# function shorten_git_path() {
#   local full_path="$PWD"
#   local git_root

#   git_root=$(git rev-parse --show-toplevel 2>/dev/null)

#   if [ -n "$git_root" ]; then
#     # If inside a Git repo, display path relative to the repo root
#     local relative_path="${full_path#"$git_root"}"
#     echo "$(basename "$git_root")${relative_path}"
#   else
#     # If not in a Git repo, do normal full path
#     echo "${full_path/$HOME/\~}"
#   fi
# }

is_git_dirty() {
  if git status --porcelain 2>/dev/null | grep -q '.*'; then
    echo "yes"
  else
    echo "no"
  fi
}

_ps1() {
  local EXIT=$?
  history -a
  
  # Background & Reset
  local BG_BLACK='\[\033[40m\]'
  local CLEAR_EOL='\[\033[K\]'
  local RESET='\[\033[0m\]'

  # Foreground colors (re-asserting BG_BLACK after FG_DEFAULT ensures safety across terminals)
  local FG_GREEN='\[\033[32m\]'
  local FG_DEFAULT='\[\033[39m\]'
  local FG_BLUE='\[\033[34m\]'
  local FG_YELLOW='\[\033[33m\]'
  local FG_RED='\[\033[31m\]'
  local FG_BRIGHT_RED='\[\033[91m\]'

  B=$(git branch >/dev/null 2>&1 && git branch | grep '\*' | cut -c 3-)

  PS1="${BG_BLACK}"
  
  if [[ $EXIT -ne 0 ]]; then
    PS1+="${FG_DEFAULT}exit "
    PS1+="${FG_RED}${EXIT}"
    PS1+="${FG_DEFAULT}; "
  fi

  PS1+="${FG_GREEN}\u "
  PS1+="${FG_DEFAULT}in "
  PS1+="${FG_BLUE}\w "

  if [[ -n "$B" ]]; then
    
    PS1+="${FG_DEFAULT}on "
    
    if [[ "$(is_git_dirty)" == "yes" ]]; then
      # B=" on ${rr}$B${x}"
      PS1+="${FG_BRIGHT_RED}${B}"
    else
      # B=" on ${y}$B${x}"
      PS1+="${FG_YELLOW}${B}"
    fi
    
  fi
  
  PS1+="${CLEAR_EOL}${RESET}\n→ "
  
  # Returns actual exit code of last command to prevent history append
  # from clobbering it
  return $EXIT
}

PROMPT_COMMAND="_ps1"

######################### Development tools ############################

if _have zoxide; then
  eval "$(zoxide init bash)"
fi

if _have fnm; then
  eval "$(fnm env --use-on-cd)"
fi

######################### Private / Work Configs #######################

_source_if "$HOME/.bash_$(hostname)"

# Automatically added by the Guix install script.
if [ -n "$GUIX_ENVIRONMENT" ]; then
  if [[ $PS1 =~ (.*)"\\$" ]]; then
    PS1="${BASH_REMATCH[1]} [env]\\\$ "
  fi
fi
