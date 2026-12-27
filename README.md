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
