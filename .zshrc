export ZSH=~/.oh-my-zsh
export TERM=xterm-256color
export PATH="$HOME/bin:$PATH"

ZSH_THEME="robbyrussell"

plugins=(
    git
    pass
    zsh-syntax-highlighting
)

ZSH_DISABLE_COMPFIX=true
source $ZSH/oh-my-zsh.sh

# Spawning a process costs ~10ms on the Mac, so init scripts are generated once per binary version.
_cached_init() {
    local bin=${commands[$1]} cache=${XDG_CACHE_HOME:-$HOME/.cache}/zsh-init/$1.zsh stamp
    [[ -n $bin ]] || return
    bin=${bin:A}
    [[ -r $cache ]] && read -r stamp < $cache
    if [[ $stamp != "# $bin" || $bin -nt $cache ]]; then
        mkdir -p ${cache:h}
        { print -r -- "# $bin"; "$@" } >| $cache.$$ && mv -f $cache.$$ $cache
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

ZSH_TMUX_FIXTERM=true
DISABLE_AUTO_UPDATE=true

export VOLTA_HOME="$HOME/.volta"
export PATH="$VOLTA_HOME/bin:$PATH"


export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --ignore-file $HOME/self/dotfiles/.rgignore'
export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --no-mouse --exact'
# catppuccin/fzf colors, flavor follows the theme line in ghostty/config
if [[ -r ~/self/dotfiles/ghostty/config && $'\n'"$(<~/self/dotfiles/ghostty/config)" == *$'\n''theme = Catppuccin Mocha'* ]]; then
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

export PATH="/usr/local/opt/gnupg@2.2/bin:$PATH"
export PATH="/opt/homebrew/opt/gnupg@2.2/bin:$PATH"
export PATH="/home/$USER/.local/bin:$PATH"

export LDFLAGS="-L/opt/homebrew/opt/sqlite/lib"
export CPPFLAGS="-I/opt/homebrew/opt/sqlite/include"
export PKG_CONFIG_PATH="/opt/homebrew/opt/sqlite/lib/pkgconfig"
export GHOSTTY_CONFIG_FILE="$HOME/self/dotfiles/ghostty/config"
