#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Brew
[ -x /home/linuxbrew/.linuxbrew/bin/brew ] && eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv bash)"

# opencode
export PATH=$HOME/.opencode/bin:$PATH
alias cppforge='~/.local/bin/cppforge'
[ -f ~/.bashrc.local ] && . ~/.bashrc.local
