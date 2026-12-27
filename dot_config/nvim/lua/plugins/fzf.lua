return {
	"ibhagwan/fzf-lua",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	cmd = "FzfLua",
	-- stylua: ignore
	keys = {
		{ "<leader><CR>",      "<cmd>FzfLua builtin<cr>",               desc = "(FZF) Builtin pickers" },
		{ "<leader><leader>",  "<cmd>FzfLua buffers<cr>",               desc = "(FZF) Buffers" },

		{ "<leader>ff",        "<cmd>FzfLua files<cr>",                 desc = "(FZF) [F]ind [F]iles" },
		{ "<leader>fg",        "<cmd>FzfLua live_grep<cr>",             desc = "(FZF) [F]ind with live [G]rep" },
		{ "<leader>fw",        "<cmd>FzfLua grep_cword<cr>",            desc = "(FZF) [F]ind [W]ord under cursor" },
		{ "<leader>fW",        "<cmd>FzfLua grep_cWORD<cr>",            desc = "(FZF) [F]ind [W]ORD under cursor" },
		{ "<leader>f/",        "<cmd>FzfLua lgrep_curbuf<cr>",          desc = "(FZF) Grep current buffer" },
		{ "<leader>fo",        "<cmd>FzfLua oldfiles<cr>",              desc = "(FZF) [O]ld files" },
		{ "<leader>fh",        "<cmd>FzfLua helptags<cr>",              desc = "(FZF) [F]ind in [H]elp" },
		{ "<leader>fr",        "<cmd>FzfLua resume<cr>",                desc = "(FZF) [R]esume last picker" },
		{ "<leader>fq",        "<cmd>FzfLua quickfix<cr>",              desc = "(FZF) [Q]uickfix list" },
		{ "<leader>ft",        "<cmd>FzfLua treesitter<cr>",            desc = "(FZF) [T]reesitter symbols" },

		{ "<leader>fd",        "<cmd>FzfLua diagnostics_document<cr>",  desc = "(FZF) [D]iagnostics (buffer)" },
		{ "<leader>fD",        "<cmd>FzfLua diagnostics_workspace<cr>", desc = "(FZF) [D]iagnostics (workspace)" },

		{ "<leader>fk",        "<cmd>FzfLua keymaps<cr>",               desc = "(FZF) [K]eymaps" },
		{ "<leader>fc",        "<cmd>FzfLua commands<cr>",              desc = "(FZF) [C]ommands" },
		{ "<leader>fm",        "<cmd>FzfLua marks<cr>",                 desc = "(FZF) [M]arks" },
		{ "<leader>fj",        "<cmd>FzfLua jumps<cr>",                 desc = "(FZF) [J]umps" },
		{ "<leader>f\"",       "<cmd>FzfLua registers<cr>",             desc = "(FZF) Registers" },
		{ "<leader>f:",        "<cmd>FzfLua command_history<cr>",       desc = "(FZF) Command history" },
		{ "<leader>fC",        "<cmd>FzfLua colorschemes<cr>",          desc = "(FZF) [C]olorschemes" },

		{ "<leader>gs",        "<cmd>FzfLua git_status<cr>",            desc = "(Git) [S]tatus" },
		{ "<leader>gc",        "<cmd>FzfLua git_commits<cr>",           desc = "(Git) [C]ommits (repo)" },
		{ "<leader>gb",        "<cmd>FzfLua git_bcommits<cr>",          desc = "(Git) Commits ([B]uffer)" },
		{ "<leader>gB",        "<cmd>FzfLua git_branches<cr>",          desc = "(Git) [B]ranches" },
		{ "<leader>gf",        "<cmd>FzfLua git_files<cr>",             desc = "(Git) Tracked [F]iles" },
		{ "<leader>gl",        "<cmd>FzfLua git_blame<cr>",             desc = "(Git) B[l]ame" },
		{ "<leader>gS",        "<cmd>FzfLua git_stash<cr>",             desc = "(Git) [S]tash" },

		{ "z=",                "<cmd>FzfLua spell_suggest<cr>",         desc = "(FZF) Spelling suggestions" },

		{ "<leader>fg",        "<cmd>FzfLua grep_visual<cr>",           mode = "x", desc = "(FZF) Grep selection" },
		{ "<leader>fw",        "<cmd>FzfLua grep_visual<cr>",           mode = "x", desc = "(FZF) Grep selection" },
		{ "<leader>f/",        "<cmd>FzfLua blines<cr>",                mode = "x", desc = "(FZF) Grep current buffer" },

		{ "<C-x><C-f>", function()
			require("fzf-lua").complete_path({
				winopts = { height = 0.4, width = 0.5, relative = "cursor" },
			})
		end, mode = "i", desc = "(FZF) Complete path" },
	},

	init = function()
		-- Registered on first use, so fzf-lua stays lazy.
		---@diagnostic disable-next-line: duplicate-set-field
		vim.ui.select = function(items, opts, on_choice)
			local ui_select = require("fzf-lua.providers.ui_select")

			if not ui_select.is_registered() then
				ui_select.register(function(ui_opts)
					ui_opts.winopts = { height = 0.4, width = 0.5, relative = "cursor" }
					if ui_opts.kind then
						ui_opts.winopts.title = (" %s "):format(ui_opts.kind)
					end
					if ui_opts.prompt and not vim.endswith(ui_opts.prompt, " ") then
						ui_opts.prompt = ui_opts.prompt .. " "
					end
					return ui_opts
				end)
			end

			return vim.ui.select(items, opts, on_choice)
		end
	end,

	opts = function()
		local actions = require("fzf-lua.actions")

		return {
			-- `hide` keeps the picker alive on <Esc>, so resume is instant.
			{ "border-fused", "hide" },

			fzf_colors = true,

			fzf_opts = {
				["--layout"] = "reverse",
				["--info"] = "inline-right",
				-- This takes over ctrl-n/ctrl-p; keymap.fzf below maps them back.
				["--history"] = vim.fn.stdpath("data") .. "/fzf-history",
			},

			defaults = {
				formatter = "path.filename_first",
			},

			winopts = {
				height = 0.85,
				width = 0.85,
				row = 0.4,
				preview = {
					layout = "flex",
					flip_columns = 100,
					horizontal = "right:55%",
					scrollbar = false,
					delay = 30,
				},
			},

			keymap = {
				builtin = {
					true,
					["<C-/>"] = "toggle-help",
					["<M-i>"] = "toggle-preview",
					["<M-w>"] = "toggle-preview-wrap",
					["<M-f>"] = "toggle-fullscreen",
					["<C-d>"] = "preview-page-down",
					["<C-u>"] = "preview-page-up",
				},
				fzf = {
					true,
					["ctrl-a"] = "toggle-all",
					["ctrl-n"] = "down-match",
					["ctrl-p"] = "up-match",
					["alt-n"] = "next-history",
					["alt-p"] = "prev-history",
				},
			},

			actions = {
				files = {
					true,
					["ctrl-q"] = actions.file_sel_to_qf,
				},
			},

			files = {
				cwd_prompt = false,
			},

			grep = {
				hidden = true,
				rg_opts = table.concat({
					"--column --line-number --no-heading --color=always",
					"--smart-case --max-columns=4096",
					"-g '!.git'",
					"-e",
				}, " "),
			},

			buffers = {
				sort_lastused = true,
			},

			oldfiles = {
				include_current_session = true,
			},

			lsp = {
				jump1 = true,
				code_actions = {
					winopts = {
						width = 0.7,
						height = 0.4,
						relative = "cursor",
						preview = { vertical = "down:60%" },
					},
				},
			},

			diagnostics = {
				multiline = 1,
			},

			previewers = {
				codeaction = { toggle_behavior = "extend" },
			},
		}
	end,
}
