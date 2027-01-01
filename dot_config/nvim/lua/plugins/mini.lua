return {
	"nvim-mini/mini.nvim",
	lazy = false,
	config = function()
		local icons = require("mini.icons")
		icons.setup()
		icons.mock_nvim_web_devicons()

		require("mini.pairs").setup()
		require("mini.statusline").setup()

		-- Keep Neovim 0.12+'s built-in `an`/`in` treesitter node selection intact.
		require("mini.ai").setup({
			mappings = {
				around_next = "",
				inside_next = "",
			},
		})

		-- This takes over the built-in `s`; use `cl` for that.
		require("mini.surround").setup()

		local diff = require("mini.diff")
		diff.setup()
		vim.keymap.set("n", "<leader>go", diff.toggle_overlay, { desc = "Toggle inline git diff overlay" })

		local clue = require("mini.clue")

		clue.setup({
			triggers = {
				-- Leader triggers
				{ mode = "n", keys = "<Leader>" },
				{ mode = "x", keys = "<Leader>" },

				-- Built-in completion
				{ mode = "i", keys = "<C-x>" },

				-- `g` key
				{ mode = "n", keys = "g" },
				{ mode = "x", keys = "g" },

				-- Marks
				{ mode = "n", keys = "'" },
				{ mode = "n", keys = "`" },
				{ mode = "x", keys = "'" },
				{ mode = "x", keys = "`" },

				-- Registers
				{ mode = "n", keys = '"' },
				{ mode = "x", keys = '"' },
				{ mode = "i", keys = "<C-r>" },
				{ mode = "c", keys = "<C-r>" },

				-- Window commands
				{ mode = "n", keys = "<C-w>" },

				-- Bracket pairs
				{ mode = "n", keys = "[" },
				{ mode = "n", keys = "]" },

				-- `z` key
				{ mode = "n", keys = "z" },
				{ mode = "x", keys = "z" },
			},

			clues = {
				clue.gen_clues.builtin_completion(),
				clue.gen_clues.g(),
				clue.gen_clues.marks(),
				clue.gen_clues.registers(),
				clue.gen_clues.windows(),
				clue.gen_clues.z(),

				{ mode = "n", keys = "<Leader>f", desc = "+find" },
				{ mode = "x", keys = "<Leader>f", desc = "+find" },
				{ mode = "n", keys = "<Leader>g", desc = "+git" },
				{ mode = "n", keys = "<Leader>c", desc = "+code" },
				{ mode = "x", keys = "<Leader>c", desc = "+code" },
				{ mode = "n", keys = "<Leader>t", desc = "+toggle" },
				{ mode = "n", keys = "<Leader>s", desc = "+select (treesitter)" },
				{ mode = "x", keys = "<Leader>s", desc = "+select (treesitter)" },
				{ mode = "n", keys = "<Leader>y", desc = "yank to clipboard" },
			},

			window = {
				delay = 300,
			},
		})
	end,
}
