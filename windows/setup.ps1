<#
.SYNOPSIS
  One-shot setup: Git Bash + fzf + WezTerm + font + all dotfiles.

.DESCRIPTION
  Run on a fresh Windows machine. Nothing else to copy.
    1. Installs via winget (skips what's already there):
       Git for Windows (git + Git Bash), fzf, WezTerm, JetBrainsMono Nerd Font
    2. Writes config files into your home folder (existing ones backed up as *.bak):
       .bashrc, .bash_profile, .inputrc, .wezterm.lua,
       .wezterm\modules\mappings.lua, .wezterm\modules\rose-pine.lua

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\setup.ps1
#>

$ErrorActionPreference = 'Stop'

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }

# --- winget ---------------------------------------------------------------
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host "winget not found. Install 'App Installer' from the Microsoft Store, then rerun." -ForegroundColor Red
    exit 1
}

function Install-Package($id, $name) {
    winget list --id $id -e --accept-source-agreements *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Step "$name already installed"
        return
    }
    Write-Step "Installing $name"
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0) { throw "Installing $name failed (winget exit code $LASTEXITCODE)" }
}

Install-Package 'Git.Git'                      'Git for Windows (Git Bash)'
Install-Package 'junegunn.fzf'                 'fzf'
Install-Package 'wez.wezterm'                  'WezTerm'
Install-Package 'DEVCOM.JetBrainsMonoNerdFont' 'JetBrainsMono Nerd Font'

# --- config files ---------------------------------------------------------
# Written with LF line endings and no BOM (bash breaks on CRLF).
function Write-ConfigFile($relPath, $content) {
    $dst = Join-Path $HOME $relPath
    $dir = Split-Path $dst -Parent
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Force $dir | Out-Null }
    if (Test-Path $dst) { Copy-Item $dst "$dst.bak" -Force }
    $text = ($content -replace "`r`n", "`n").TrimEnd("`n") + "`n"
    [IO.File]::WriteAllText($dst, $text, (New-Object Text.UTF8Encoding $false))
    Write-Step "Wrote ~\$relPath"
}

Write-ConfigFile '.bashrc' @'
# Git Bash interactive config

# History: save after every command (tabs closed with Ctrl+W don't exit cleanly)
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend
PROMPT_COMMAND="history -a${PROMPT_COMMAND:+; $PROMPT_COMMAND}"

# Prompt: one line, path + git branch
if declare -F __git_ps1 >/dev/null; then
  PS1='\[\e[33m\]\w\[\e[36m\]$(__git_ps1 " (%s)")\[\e[0m\] '
else
  PS1='\[\e[33m\]\w\[\e[0m\] '
fi

# Aliases
alias ll='ls -lah --color=auto'
alias ls='ls --color=auto'
alias gs='git status'
alias ..='cd ..'

# fzf project jump: pick a folder from the dev dirs and cd into it
fcd() {
  local roots=(~/dev ~/dev/games ~/dev/web ~/games ~/Downloads) existing=() r dir
  for r in "${roots[@]}"; do [ -d "$r" ] && existing+=("$r"); done
  [ ${#existing[@]} -eq 0 ] && { echo "no dev dirs found"; return 1; }
  dir=$(find "${existing[@]}" -mindepth 0 -maxdepth 1 -type d -not -name '.*' 2>/dev/null \
        | sort -u | fzf --height 40% --reverse --prompt 'dir> ') || return
  cd "$dir"
}
# Ctrl+F: clear line and run fcd (leading space keeps it out of history)
bind '"\C-f": "\C-a\C-k fcd\C-m"'

# Ctrl+R: fzf history search, newest first, duplicates removed
fzf_hist() {
  local cmd
  cmd=$(HISTTIMEFORMAT= history | sed 's/^ *[0-9]*\*\? *//' | tac | awk '!seen[$0]++' \
        | fzf --height 40% --reverse --scheme=history --tiebreak=index \
              --prompt 'hist> ' --query "$READLINE_LINE") || return
  READLINE_LINE=$cmd
  READLINE_POINT=${#cmd}
}
bind -x '"\C-r": fzf_hist'
'@

Write-ConfigFile '.bash_profile' @'
# Login shell config. Keep settings in ~/.bashrc.
[ -f ~/.bashrc ] && . ~/.bashrc
'@

Write-ConfigFile '.inputrc' @'
# Keep Git's system defaults
$include /etc/inputrc

# Case-insensitive tab completion
set completion-ignore-case on
# Show all matches on first Tab
set show-all-if-ambiguous on
# Up/Down search history by typed prefix
"\e[A": history-search-backward
"\e[B": history-search-forward
'@

Write-ConfigFile '.wezterm.lua' @'
-- Pull in the wezterm API
local wezterm = require("wezterm")
local mappings = require("modules.mappings")
local config = wezterm.config_builder()
local theme = require("modules.rose-pine")
local mux = wezterm.mux

-- Show which key table is active in the status area
wezterm.on("update-right-status", function(window, pane)
	local name = window:active_key_table()
	if name then
		name = "TABLE: " .. name
	end
	window:set_right_status(name or "")
end)

-- fullscreen app on start
wezterm.on("gui-startup", function()
	local tab, pane, window = mux.spawn_window({})
	window:gui_window():maximize()
end)

config.default_prog = { "C:\\Program Files\\Git\\bin\\bash.exe", "-l" }
-- config.default_prog = { "powershell.exe" }
--config.default_domain = "WSL:Ubuntu-22.04"
-- config.color_scheme = "Poimandres"
config.colors = theme.main.colors()
config.window_close_confirmation = "NeverPrompt"
-- config.max_fps = 144
-- config.tab_bar_at_bottom = true
-- config.colors = {
-- 	cursor_bg = "#A6ACCD",
-- 	cursor_border = "#A6ACCD",
-- 	cursor_fg = "#1B1E28",
-- }
-- font
config.font = wezterm.font("JetBrainsMono NF", { weight = "Medium" })
config.font_size = 15
config.harfbuzz_features = { "calt=0", "clig=0", "liga=0" }
-- config.line_height = 1.3
config.use_fancy_tab_bar = false
-- config.tab_max_width = 999999
-- config.window_padding = {
-- 	left = 30,
-- 	right = 30,
-- 	top = 30,
-- 	bottom = 30,
-- }
config.window_decorations = "RESIZE"
config.inactive_pane_hsb = {
	brightness = 0.7,
}
config.leader = mappings.leader
config.keys = mappings.keys
config.key_tables = mappings.key_tables

return config
'@

Write-ConfigFile '.wezterm\modules\mappings.lua' @'
local wezterm = require("wezterm")
local act = wezterm.action

return {
	leader = { key = "Space", mods = "SHIFT" },

	keys = {
		-- Ctrl+F handled by bash `fcd` in ~/.bashrc
		{
			key = "-",
			action = act.SendKey({ key = "-" }),
		},
		{ key = "v", mods = "CTRL", action = act.PasteFrom("Clipboard") },
		{
			key = "w",
			mods = "CTRL",
			action = wezterm.action.CloseCurrentTab({ confirm = false }),
		},
		{
			key = "t",
			mods = "CTRL",
			action = act.SpawnTab("CurrentPaneDomain"),
		},
		{
			key = "w",
			mods = "LEADER",
			action = act.CloseCurrentPane({ confirm = true }),
		},

		-- activate resize mode
		{
			key = "r",
			mods = "LEADER",
			action = act.ActivateKeyTable({
				name = "resize_pane",
				one_shot = false,
			}),
		},

		-- focus panes
		{
			key = "k",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Left"),
		},
		{
			key = "i",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Right"),
		},
		{
			key = "e",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Up"),
		},
		{
			key = "n",
			mods = "LEADER",
			action = act.ActivatePaneDirection("Down"),
		},

		-- add new panes
		{
			key = "v",
			mods = "LEADER",
			action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
		},
		{
			key = "h",
			mods = "LEADER",
			action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
		},
	},

	key_tables = {
		resize_pane = {
			{ key = "LeftArrow", action = act.AdjustPaneSize({ "Left", 5 }) },
			{ key = "k", action = act.AdjustPaneSize({ "Left", 5 }) },

			{ key = "RightArrow", action = act.AdjustPaneSize({ "Right", 5 }) },
			{ key = "i", action = act.AdjustPaneSize({ "Right", 5 }) },

			{ key = "UpArrow", action = act.AdjustPaneSize({ "Up", 2 }) },
			{ key = "e", action = act.AdjustPaneSize({ "Up", 2 }) },

			{ key = "DownArrow", action = act.AdjustPaneSize({ "Down", 2 }) },
			{ key = "n", action = act.AdjustPaneSize({ "Down", 2 }) },

			{ key = "Escape", action = "PopKeyTable" },
		},
	},
}
'@

Write-ConfigFile '.wezterm\modules\rose-pine.lua' @'
-- Copyright (c) 2022 rose-pine

-- repository: https://github.com/neapsix/wezterm
-- license: MIT

local main = {}

local main_palette = {
	-- base = '#191724',
	base = "#000000",
	overlay = "#26233a",
	muted = "#6e6a86",
	text = "#e0def4",
	love = "#eb6f92",
	gold = "#f6c177",
	rose = "#ebbcba",
	pine = "#31748f",
	foam = "#9ccfd8",
	iris = "#c4a7e7",
	highlight_high = "#524f67",
}

local main_active_tab = {
	bg_color = main_palette.overlay,
	fg_color = main_palette.text,
}

local main_inactive_tab = {
	bg_color = main_palette.base,
	fg_color = main_palette.muted,
}

function main.colors()
	return {
		foreground = main_palette.text,
		background = main_palette.base,
		cursor_bg = main_palette.highlight_high,
		cursor_border = main_palette.highlight_high,
		cursor_fg = main_palette.text,
		selection_bg = "#2a283e",
		selection_fg = main_palette.text,

		ansi = {
			main_palette.overlay,
			main_palette.love,
			main_palette.pine,
			main_palette.gold,
			main_palette.foam,
			main_palette.iris,
			main_palette.rose,
			main_palette.text,
		},

		brights = {
			main_palette.muted,
			main_palette.love,
			main_palette.pine,
			main_palette.gold,
			main_palette.foam,
			main_palette.iris,
			main_palette.rose,
			main_palette.text,
		},

		tab_bar = {
			background = main_palette.base,
			active_tab = main_active_tab,
			inactive_tab = main_inactive_tab,
			inactive_tab_hover = main_active_tab,
			new_tab = main_inactive_tab,
			new_tab_hover = main_active_tab,
			inactive_tab_edge = main_palette.muted, -- (Fancy tab bar only)
		},
	}
end

function main.window_frame() -- (Fancy tab bar only)
	return {
		active_titlebar_bg = main_palette.base,
		inactive_titlebar_bg = main_palette.base,
	}
end

local moon = {}

local moon_palette = {
	base = "#232136",
	overlay = "#393552",
	muted = "#6e6a86",
	text = "#e0def4",
	love = "#eb6f92",
	gold = "#f6c177",
	-- rose = '#ea9a97',
	pine = "#3e8fb0",
	foam = "#9ccfd8",
	iris = "#c4a7e7",
	-- highlight_high = '#56526e',
}

local moon_active_tab = {
	bg_color = moon_palette.overlay,
	fg_color = moon_palette.text,
}

local moon_inactive_tab = {
	bg_color = moon_palette.base,
	fg_color = moon_palette.muted,
}

function moon.colors()
	return {
		foreground = moon_palette.text,
		background = moon_palette.base,
		cursor_bg = "#59546d",
		cursor_border = "#59546d",
		cursor_fg = moon_palette.text,
		selection_bg = moon_palette.overlay,
		selection_fg = moon_palette.text,

		ansi = {
			moon_palette.overlay,
			moon_palette.love,
			moon_palette.pine,
			moon_palette.gold,
			moon_palette.foam,
			moon_palette.iris,
			"#ebbcba", -- replacement for rose,
			moon_palette.text,
		},

		brights = {
			"#817c9c", -- replacement for muted,
			moon_palette.love,
			moon_palette.pine,
			moon_palette.gold,
			moon_palette.foam,
			moon_palette.iris,
			"#ebbcba", -- replacement for rose,
			moon_palette.text,
		},

		tab_bar = {
			background = moon_palette.base,
			active_tab = moon_active_tab,
			inactive_tab = moon_inactive_tab,
			inactive_tab_hover = moon_active_tab,
			new_tab = moon_inactive_tab,
			new_tab_hover = moon_active_tab,
			inactive_tab_edge = moon_palette.muted, -- (Fancy tab bar only)
		},
	}
end

function moon.window_frame() -- (Fancy tab bar only)
	return {
		active_titlebar_bg = moon_palette.base,
		inactive_titlebar_bg = moon_palette.base,
	}
end

local dawn = {}

local dawn_palette = {
	base = "#faf4ed",
	overlay = "#f2e9e1",
	muted = "#9893a5",
	text = "#575279",
	love = "#b4637a",
	gold = "#ea9d34",
	rose = "#d7827e",
	pine = "#286983",
	foam = "#56949f",
	iris = "#907aa9",
	-- highlight_high = '#cecacd',
}

local dawn_active_tab = {
	bg_color = dawn_palette.overlay,
	fg_color = dawn_palette.text,
}

local dawn_inactive_tab = {
	bg_color = dawn_palette.base,
	fg_color = dawn_palette.muted,
}

function dawn.colors()
	return {
		foreground = dawn_palette.text,
		background = dawn_palette.base,
		cursor_bg = dawn_palette.muted,
		cursor_border = dawn_palette.muted,
		cursor_fg = dawn_palette.text,
		selection_bg = dawn_palette.overlay,
		selection_fg = dawn_palette.text,

		ansi = {
			"#f2e9de",
			dawn_palette.love,
			dawn_palette.pine,
			dawn_palette.gold,
			dawn_palette.foam,
			dawn_palette.iris,
			dawn_palette.rose,
			dawn_palette.text,
		},

		brights = {
			"#6e6a86", -- muted from rose-pine palette
			dawn_palette.love,
			dawn_palette.pine,
			dawn_palette.gold,
			dawn_palette.foam,
			dawn_palette.iris,
			dawn_palette.rose,
			dawn_palette.text,
		},

		tab_bar = {
			background = dawn_palette.base,
			active_tab = dawn_active_tab,
			inactive_tab = dawn_inactive_tab,
			inactive_tab_hover = dawn_active_tab,
			new_tab = dawn_inactive_tab,
			new_tab_hover = dawn_active_tab,
			inactive_tab_edge = dawn_palette.muted, -- (Fancy tab bar only)
		},
	}
end

function dawn.window_frame() -- (Fancy tab bar only)
	return {
		active_titlebar_bg = dawn_palette.base,
		inactive_titlebar_bg = dawn_palette.base,
	}
end

return {
	main = main,
	moon = moon,
	dawn = dawn,
}
'@


# --- check ----------------------------------------------------------------
$bash = 'C:\Program Files\Git\bin\bash.exe'
if (-not (Test-Path $bash)) {
    Write-Host "Git Bash not found at $bash - WezTerm's default_prog in ~\.wezterm.lua needs that path." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Done. Start WezTerm - it opens Git Bash with everything set up." -ForegroundColor Green
