-- Editor options (the Lua equivalent of `set ...` in vimscript)

vim.g.mapleader = " " -- must be set before lazy.nvim loads plugins

local opt = vim.opt

opt.ruler = true -- show cursor position
opt.laststatus = 2 -- always show the status bar
opt.number = true -- absolute number on the cursor line...
opt.relativenumber = true -- ...relative numbers everywhere else (hybrid mode)
opt.cursorline = true -- highlight the line of the cursor
opt.showtabline = 2 -- always display the tabline
opt.termguicolors = true -- 24-bit colors, required for hex highlight values

-- vim.g.theme = "kanagawa"
-- vim.g.theme = "catppuccin"
-- vim.g.theme = "tokyonight"
-- vim.g.theme = "tokyonight-night"
-- vim.g.theme = "tokyonight-storm"
-- vim.g.theme = "tokyonight-day"
vim.g.theme = "tokyonight-moon"
