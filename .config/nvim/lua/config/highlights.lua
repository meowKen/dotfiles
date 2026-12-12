-- Custom highlight overrides, reapplied after any :colorscheme
-- so a plugin colorscheme can't silently overwrite them.

local function apply()
	-- Line numbers in light gray
	vim.api.nvim_set_hl(0, "LineNr", { fg = "#b0b0b0" })
	-- Current line number slightly brighter and bold
	vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#d0d0d0", bold = true })
	-- Cursor line: light accent of the background
	vim.api.nvim_set_hl(0, "CursorLine", { bg = "#2c2c34" })
end

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("MyHighlights", { clear = true }),
	callback = apply,
})

-- Apply once now, since no colorscheme is loaded at startup
apply()
