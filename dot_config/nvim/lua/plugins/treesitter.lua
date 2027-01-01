-- Grow the selection to the enclosing scope.
local function select_scope()
	local parser = vim.treesitter.get_parser(0)
	local query = parser and vim.treesitter.query.get(parser:lang(), "locals")
	if not parser or not query then
		return
	end

	local trees = parser:parse()
	local root = trees and trees[1] and trees[1]:root()
	if not root then
		return
	end
	local scopes = {}
	for id, node in query:iter_captures(root, 0) do
		if query.captures[id] == "local.scope" then
			scopes[node:id()] = true
		end
	end

	local lines = vim.fn.getregionpos(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
	local first, last = lines[1][1], lines[#lines][2]
	-- The column is 0 on an empty line.
	local range = { first[2] - 1, math.max(first[3] - 1, 0), last[2] - 1, last[3] }
	local node = root:named_descendant_for_range(unpack(range))
	local steps = 0
	while node do
		local node_range = { node:range() }
		if not vim.deep_equal(node_range, range) then
			steps, range = steps + 1, node_range
		end
		if steps > 0 and scopes[node:id()] then
			break
		end
		node = node:parent()
	end
	if steps > 0 then
		vim.treesitter.select("parent", steps)
	end
end

local function set_textobject_keys(buf)
	local select = require("nvim-treesitter-textobjects.select")
	local swap = require("nvim-treesitter-textobjects.swap")
	local move = require("nvim-treesitter-textobjects.move")

	local function map(modes, lhs, action, query, desc)
		vim.keymap.set(modes, lhs, function()
			action(query, "textobjects")
		end, { buf = buf, silent = true, desc = desc .. " " .. query })
	end

	-- stylua: ignore start
	map({ "x", "o" }, "af", select.select_textobject, "@function.outer",  "Select textobject")
	map({ "x", "o" }, "if", select.select_textobject, "@function.inner",  "Select textobject")
	map({ "x", "o" }, "ac", select.select_textobject, "@class.outer",     "Select textobject")
	map({ "x", "o" }, "ic", select.select_textobject, "@class.inner",     "Select textobject")
	map({ "x", "o" }, "aa", select.select_textobject, "@parameter.outer", "Select textobject")
	map({ "x", "o" }, "ia", select.select_textobject, "@parameter.inner", "Select textobject")

	map("n", "<leader>a", swap.swap_next,     "@parameter.inner", "Swap next")
	map("n", "<leader>A", swap.swap_previous, "@parameter.inner", "Swap previous")

	map({ "n", "x", "o" }, "]m", move.goto_next_start,     "@function.outer", "Goto next start")
	map({ "n", "x", "o" }, "]]", move.goto_next_start,     "@class.outer",    "Goto next start")
	map({ "n", "x", "o" }, "]M", move.goto_next_end,       "@function.outer", "Goto next end")
	map({ "n", "x", "o" }, "][", move.goto_next_end,       "@class.outer",    "Goto next end")
	map({ "n", "x", "o" }, "[m", move.goto_previous_start, "@function.outer", "Goto previous start")
	map({ "n", "x", "o" }, "[[", move.goto_previous_start, "@class.outer",    "Goto previous start")
	map({ "n", "x", "o" }, "[M", move.goto_previous_end,   "@function.outer", "Goto previous end")
	map({ "n", "x", "o" }, "[]", move.goto_previous_end,   "@class.outer",    "Goto previous end")
	-- stylua: ignore end
end

return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		-- The main branch does not support lazy-loading.
		lazy = false,
		build = ":TSUpdate",
		dependencies = { "nvim-treesitter/nvim-treesitter-textobjects" },

		-- stylua: ignore
		keys = {
			{ "<leader>ss", "vin", remap = true, silent = true, desc = "Start selecting nodes with nvim-treesitter" },
			{ "<leader>si", "an", mode = "x", remap = true, silent = true, desc = "Increment selection to named node" },
			{ "<leader>sc", select_scope, mode = "x", silent = true, desc = "Increment selection to surrounding scope" },
			{ "<leader>sd", "in", mode = "x", remap = true, silent = true, desc = "Shrink selection to previous named node" },
		},

		config = function()
			vim.filetype.add({
				pattern = {
					[".*/waybar/config"] = "jsonc",
					[".*/dunst/dunstrc"] = "dosini",
					[".*/kitty/.+%.conf"] = "bash",
					[".*/hypr/.+%.conf"] = "hyprlang",
				},
			})

			local ts = require("nvim-treesitter")
			-- The default install directory is ignored if it doesn't exist at startup.
			ts.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

			local base_install
			-- The CLI can be installed but not run on older distros, so try it.
			local ok, cli = pcall(vim.system, { "tree-sitter", "--version" })
			if ok and cli:wait().code == 0 and vim.fn.executable("cc") == 1 then
				base_install = ts.install({
					"c",
					"lua",
					"vim",
					"vimdoc",
					"query",
					"javascript",
					"typescript",
					"tsx",
					"json",
					"css",
					"markdown",
					"markdown_inline",
				})
			end

			local available = ts.get_available()
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
				desc = "Start treesitter, installing the parser if it is missing",
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang then
						return
					end

					local function start()
						if vim.api.nvim_buf_is_valid(args.buf) and pcall(vim.treesitter.start, args.buf, lang) then
							if vim.treesitter.query.get(lang, "textobjects") then
								set_textobject_keys(args.buf)
							end
						end
					end

					if vim.treesitter.language.add(lang) then
						start()
					elseif base_install and vim.list_contains(available, lang) then
						-- Two installs of the same parser block each other.
						base_install:await(function()
							ts.install(lang):await(vim.schedule_wrap(start))
						end)
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		lazy = true,
		opts = {
			select = { lookahead = true },
			move = { set_jumps = true },
		},
	},
}
