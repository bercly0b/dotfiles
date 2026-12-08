#!/bin/bash

set -e

_print () {
    if [[ $(command -v tput) ]]; then
        echo "$(tput setaf 2)### $1$(tput sgr0)"
    else
        echo "### $1"
    fi
}

_print "Updating packages information"
sudo apt update

_print "Installing dependencies"
sudo apt install -y zsh-syntax-highlighting tmux fd-find ripgrep htop sysstat libffi-dev libcurl4-gnutls-dev librtmp-dev
sudo ln -s $(which fdfind) /bin/fd

# nvim
_print "Installing Neovim"
mkdir -p ~/.local
curl -sL https://github.com/neovim/neovim/releases/download/v0.11.4/nvim-linux-x86_64.tar.gz \
    | tar -xz --strip-components=1 -C ~/.local

# tmux tmp
_print "Installing tmux plugin manager"
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm

# starship
_print "Installing starship"
mkdir -p ~/.local/bin
curl -sS https://starship.rs/install.sh | sh -s -- -y -b ~/.local/bin

# fzf
_print "Installing fzf"
git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
yes | ~/.fzf/install

# npm deps
_print "Installing npm deps"
sudo npm install -g typescript typescript-language-server eslint_d

# set vim as git editor
git config --global core.editor "vi"

mkdir ~/self
mkdir -p ~/.config/nvim

_print "Applying configs"
git clone https://github.com/bercly0b/dotfiles.git ~/self/dotfiles

ln -s ~/self/dotfiles/lua ~/.config/nvim/lua
ln -s ~/self/dotfiles/snippets ~/.config/nvim/snippets

echo "require('init')" > ~/.config/nvim/init.lua
echo "source-file ~/self/dotfiles/.tmux.conf" > ~/.tmux.conf
echo "source ~/self/dotfiles/.zshrc" > ~/.zshrc

_print "Done!"
