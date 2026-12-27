# Dependencies
```
sudo apt-get install -y stow
sudo apt install fzf

Install oh-my-zsh now
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

cd ~/.dotfiles/zsh
git clone --depth 1 -- https://github.com/marlonrichert/zsh-autocomplete.git

```

# How to use gnu stow
```
stow --adopt -vt ~ *
stow --adopt -vt ~ */
stow -t ~ */
```


#install zsh autocomplete

# Windows (Git Bash + WezTerm)

One script installs Git for Windows, fzf, WezTerm and JetBrainsMono Nerd Font via winget,
then writes `.bashrc`, `.bash_profile`, `.inputrc` and the WezTerm config into your home folder
(existing files are backed up as `*.bak`).

```powershell
irm https://raw.githubusercontent.com/SvenRehm/.dotfiles/main-windows/windows/setup.ps1 | iex
```

Or from a clone:

```powershell
powershell -ExecutionPolicy Bypass -File .\windows\setup.ps1
```
