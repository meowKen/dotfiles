-- Bootstrap lazy.nvim: clone it on first start if it isn't installed yet
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	-- every file in lua/plugins/ returning a spec is loaded as a plugin
	spec = { { import = "plugins" } },
	-- don't auto-check for plugin updates in the background
	checker = { enabled = false },
})

vim.cmd.colorscheme(vim.g.theme)
