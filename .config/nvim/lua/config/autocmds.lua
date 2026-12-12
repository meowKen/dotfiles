vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
	group = vim.api.nvim_create_augroup("AutoRefresh", { clear = true }),
        command = "checktime",
})
