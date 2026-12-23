export TERM=xterm-256color
export PATH="$HOME/bin:$PATH"

HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=10000
setopt extended_history share_history hist_ignore_dups hist_ignore_space

setopt interactive_comments

setopt complete_in_word always_to_end
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
autoload -Uz compinit
_zcompdump=(${ZDOTDIR:-$HOME}/.zcompdump(N.mh-24))
if (( $#_zcompdump )); then
    compinit -C
else
    compinit -u && touch ${ZDOTDIR:-$HOME}/.zcompdump
fi
unset _zcompdump

WORDCHARS=''
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
bindkey '^[[3~' delete-char '^[[Z' reverse-menu-complete

if [[ $OSTYPE == darwin* ]]; then
    alias ls='ls -G'
else
    alias ls='ls --color=tty'
fi
alias grep='grep --color=auto --exclude-dir={.bzr,CVS,.git,.hg,.svn,.idea,.tox,.venv,venv}'

export LESS=-R

# Spawning a process costs ~10ms on the Mac, so init scripts are generated once per binary version.
_cached_init() {
    local bin=${commands[$1]} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh-init/$1.zsh stamp
    [[ -n $bin ]] || return
    bin=${bin:A}
    [[ -r $cache ]] && read -r stamp < $cache
    if [[ $stamp != "# $bin" || $bin -nt $cache ]]; then
        mkdir -p ${cache:h}
        { print -r -- "# $bin"; "${@:2}" } >| $cache.$$ && mv -f $cache.$$ $cache
    fi
    source $cache
}

bindkey '^[b' backward-word
bindkey '^[f' forward-word

# ESC+k -> clear screen
bindkey '^[k' clear-screen

alias gs='git status --short '
alias ga='git add '
alias gb='git branch --sort=-committerdate '
alias gc='git commit'
alias gd='git diff'
alias go='git checkout '
alias gw='git worktree '

alias got='git '
alias get='git '

alias top='htop'
alias vim='nvim'
alias tmux='tmux -2'

export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --ignore-file $HOME/self/dotfiles/.rgignore'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --no-mouse --exact'
# Rex has its own theme that follows the system appearance, so there fzf takes
# colors from the terminal palette. Elsewhere: catppuccin/fzf colors, flavor
# follows the theme line in ghostty/config
if [[ $TERM_PROGRAM == rex ]]; then
    FZF_DEFAULT_OPTS+=" \
--color=16,bg:-1,bg+:-1,gutter:-1,fg:-1,fg+:-1:reverse \
--color=hl:1,hl+:1:reverse,prompt:5,pointer:5,info:8 \
--color=border:8,marker:4,spinner:3,header:1"
elif [[ -r ~/self/dotfiles/ghostty/config && $'\n'"$(<~/self/dotfiles/ghostty/config)" == *$'\n''theme = Catppuccin Mocha'* ]]; then
    FZF_DEFAULT_OPTS+=" \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A \
--color=border:#6C7086,label:#CDD6F4"
else
    FZF_DEFAULT_OPTS+=" \
--color=bg+:#CCD0DA,bg:#EFF1F5,spinner:#DC8A78,hl:#D20F39 \
--color=fg:#4C4F69,header:#D20F39,info:#8839EF,pointer:#DC8A78 \
--color=marker:#7287FD,fg+:#4C4F69,prompt:#8839EF,hl+:#D20F39 \
--color=selected-bg:#BCC0CC \
--color=border:#9CA0B0,label:#4C4F69"
fi

[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

export PATH="$HOME/.local/bin:$PATH"

export STARSHIP_CONFIG=~/self/dotfiles/starship.toml
_starship_init() { starship init zsh --print-full-init | grep -v '^PROMPT2=' }
_cached_init starship _starship_init
unfunction _starship_init
RPROMPT=
PROMPT=${PROMPT/'$('/'$(GIT_CONFIG_NOSYSTEM=1 '}

for _zsh_hl in /opt/homebrew/share /usr/share; do
    if [[ -r $_zsh_hl/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
        source $_zsh_hl/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
        break
    fi
done
unset _zsh_hl
