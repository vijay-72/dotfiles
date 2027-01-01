-- Neovim's own gr* maps would make our `gr` wait.
for _, lhs in ipairs({ "grn", "gra", "grr", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
	pcall(vim.keymap.del, "x", lhs)
end

-- Indent when entering insert on a blank line.
local function autoindent(key)
	return function()
		return not vim.api.nvim_get_current_line():match("%g") and '"_cc' or key
	end
end
vim.keymap.set("n", "I", autoindent("I"), { expr = true, silent = true, desc = "Insert at line start" })
vim.keymap.set("n", "i", autoindent("i"), { expr = true, silent = true, desc = "Insert" })
vim.keymap.set("n", "a", autoindent("a"), { expr = true, silent = true, desc = "Append" })
vim.keymap.set("n", "A", autoindent("A"), { expr = true, silent = true, desc = "Append at line end" })

vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { silent = true, desc = "Go to window below" })
vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { silent = true, desc = "Go to window above" })
vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { silent = true, desc = "Go to window right" })
vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { silent = true, desc = "Go to window left" })

vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { silent = true, desc = "Clear search highlight" })

vim.keymap.set({ "n", "x" }, "<leader>y", [["+y]], { silent = true, desc = "Yank to system clipboard" })
vim.keymap.set("n", "<leader>Y", [["+Y]], { silent = true, desc = "Yank line to system clipboard" })
vim.keymap.set({ "n", "x" }, "<leader>yp", function()
	local path = vim.fn.expand("%:.")
	if path == "" then
		return
	end
	local mode = vim.fn.mode()
	local ref
	if mode == "v" or mode == "V" or mode == "\22" then
		local l1 = vim.fn.line("v")
		local l2 = vim.fn.line(".")
		if l1 > l2 then
			l1, l2 = l2, l1
		end
		ref = l1 == l2 and ("@%s:%d"):format(path, l1) or ("@%s:%d-%d"):format(path, l1, l2)
	else
		ref = ("@%s:%d"):format(path, vim.fn.line("."))
	end
	vim.fn.setreg("+", ref)
	vim.notify("Copied " .. ref, vim.log.levels.INFO)
end, { silent = true, desc = "Yank @path:line(s) for agent context" })
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })
vim.keymap.set("x", "<", "<gv", { silent = true, desc = "Dedent selection" })
vim.keymap.set("x", ">", ">gv", { silent = true, desc = "Indent selection" })

vim.keymap.set("n", "]q", "<cmd>cnext<cr>zz", { silent = true, desc = "Next quickfix item" })
vim.keymap.set("n", "[q", "<cmd>cprev<cr>zz", { silent = true, desc = "Previous quickfix item" })
vim.keymap.set("n", "<leader>q", function()
	local win = vim.iter(vim.fn.getwininfo()):find(function(w)
		return w.quickfix == 1
	end)
	vim.cmd(win and "cclose" or "botright copen")
end, { silent = true, desc = "Toggle quickfix list" })

vim.keymap.set("n", "<leader>e", function()
	vim.diagnostic.open_float()
end, { silent = true, desc = "Show diagnostic under cursor" })
vim.keymap.set("n", "]e", function()
	vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, { silent = true, desc = "Next error" })
vim.keymap.set("n", "[e", function()
	vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, { silent = true, desc = "Previous error" })

local virtual_text = vim.diagnostic.config().virtual_text
vim.keymap.set("n", "<leader>tv", function()
	local shown = vim.diagnostic.config().virtual_lines
	vim.diagnostic.config({
		virtual_lines = not shown and { current_line = true } or false,
		virtual_text = shown and virtual_text or false,
	})
end, { silent = true, desc = "Toggle virtual lines / virtual text" })
