return {
	"sainnhe/gruvbox-material",
	lazy = false,
	priority = 1000,
	config = function()
		vim.g.gruvbox_material_background = "hard"
		vim.g.gruvbox_material_foreground = "original"
		vim.g.gruvbox_material_transparent_background = 1
		vim.g.gruvbox_material_current_word = "grey background"
		vim.cmd.colorscheme("gruvbox-material")
		vim.api.nvim_set_hl(0, "Pmenu", { link = "Normal" })

		vim.api.nvim_set_hl(0, "@punctuation.bracket", { fg = "#a89984" })
		vim.api.nvim_set_hl(0, "@variable.parameter", { fg = "#83a598" })
		vim.api.nvim_set_hl(0, "@lsp.type.parameter", { fg = "#83a598" })
		vim.api.nvim_set_hl(0, "LspInlayHint", { fg = "#7c6f64" })
	end,
}
