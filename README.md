# dotfiles

Configuration files for zsh, tmux and neovim

## Installation
```bash
sudo apt update && sudo apt install -y zsh
chsh -s "$(which zsh)"

# next script will overwrite your zsh, neovim and tmux config files in home dir. be careful
bash -c "$(curl -fsSL https://raw.githubusercontent.com/bercly0b/dotfiles/master/init-env.sh)"
source ~/.zshrc

# do not forget!
git config --global user.name "USERNAME"
git config --global user.email "MY_NAME@example.com"
```


## Ghosty config

```bash
mkdir -p ~/.config/ghostty
ln -sf ~/self/dotfiles/ghostty/config ~/.config/ghostty/config
```


## Rex config

```bash
mkdir -p ~/.config/rex
echo 'dofile(os.getenv("HOME") .. "/self/dotfiles/rex/init.lua")' > ~/.config/rex/init.lua
rex config check && rex config reload
```


## Manual installation

First install dependencies

### dependencies
- [neovim](https://neovim.io/)
- [lazy.nvim](https://lazy.folke.io/)
- [tmux](https://github.com/tmux/tmux)
- [tpm](https://github.com/tmux-plugins/tpm)
- [zsh](https://www.zsh.org/)
- [starship](https://starship.rs/)
- [zsh-syntax-highlighting](https://github.com/zsh-users/zsh-syntax-highlighting/blob/master/INSTALL.md)
- [fzf](https://github.com/junegunn/fzf)
- [fd-find](https://github.com/sharkdp/fd)
- [ripgrep](https://github.com/BurntSushi/ripgrep)
- [iterm2](https://iterm2.com/)

Next clone and init this repository

```bash
mkdir ~/self
git clone https://github.com/bercly0b/dotfiles.git ~/self/dotfiles

ln -s ~/self/dotfiles/lua ~/.config/nvim/lua
ln -s ~/self/dotfiles/snippets ~/.config/nvim/snippets

# next commands will overwrite your zsh, neovim and tmux config files in home dir. be careful
echo "require('init')" > ~/.config/nvim/init.lua
echo "source-file ~/self/dotfiles/.tmux.conf" > ~/.tmux.conf
echo "source ~/self/dotfiles/.zshrc" > ~/.zshrc
rm ~/.config/nvim/init.vim
```
