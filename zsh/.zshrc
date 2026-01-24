export ZSH="$HOME/.oh-my-zsh"
export PATH="$PATH:/snap/bin"

setopt histignorealldups sharehistory

HISTSIZE=1000
SAVEHIST=1000
HISTFILE=~/.zsh_history
# bindkey -s ^f "cd \$(find ~/dev ~/.config -mindepth 1 -maxdepth 1 -type d | fzf)"
fzf_cd_nvim() {
  local dir
  dir=$(find ~/dev ~/.config ~/.dotfiles -mindepth 1 -maxdepth 1 -type d | fzf) || return
  cd "$dir" || return
  nvim .
}

zle -N fzf_cd_nvim
bindkey '^f' fzf_cd_nvim

zle_fg() {
  fg
}

zle -N zle_fg
bindkey '^Z' zle_fg

ZSH_THEME="robbyrussell"
bindkey '^[[1;5D' backward-word
bindkey '^[[1;5C' forward-word
plugins=(git dnf pass zsh-autosuggestions)
source $ZSH/oh-my-zsh.sh
alias ll='ls -alFh'
export PATH="$PATH:/opt/nvim-linux-x86_64/bin"

# opencode
export PATH=/home/njem/.opencode/bin:$PATH
