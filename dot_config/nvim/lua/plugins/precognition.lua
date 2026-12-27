return {
	"tris203/precognition.nvim",
	event = "VeryLazy",
	-- stylua: ignore
	keys = {
		{ "<leader>tp", function() require("precognition").toggle() end, desc = "(Precognition) Toggle hints" },
		{ "<leader>tP", function() require("precognition").peek() end,   desc = "(Precognition) Peek hints (until next move)" },
	},
	opts = {
		startVisible = false,
	},
}
