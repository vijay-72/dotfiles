vim.api.nvim_create_autocmd("TextYankPost", {
	desc = "Highlight when yanking (copying) text",
	group = vim.api.nvim_create_augroup("user_highlight_yank", { clear = true }),
	callback = function()
		vim.hl.hl_op()
	end,
})

local checktime_group = vim.api.nvim_create_augroup("user_checktime", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "CursorHoldI", "TermClose", "TermLeave" }, {
	desc = "Reload buffers modified externally (e.g. by AI agents)",
	group = checktime_group,
	callback = function(args)
		if vim.fn.mode() ~= "c" and vim.bo[args.buf].buftype == "" then
			vim.cmd("silent! checktime")
		end
	end,
})

vim.api.nvim_create_autocmd("FileChangedShellPost", {
	desc = "Notify when a buffer is reloaded from disk",
	group = checktime_group,
	callback = function()
		vim.notify("File reloaded from disk", vim.log.levels.INFO)
	end,
})
