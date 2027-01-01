local servers = {}
for name, kind in vim.fs.dir(vim.fn.stdpath("config") .. "/lsp") do
	if kind == "file" and name:match("%.lua$") then
		table.insert(servers, vim.fn.fnamemodify(name, ":r"))
	end
end

vim.diagnostic.config({
	severity_sort = true,
	underline = true,
	update_in_insert = false,
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚 ",
			[vim.diagnostic.severity.WARN] = "󰀪 ",
			[vim.diagnostic.severity.INFO] = "󰋽 ",
			[vim.diagnostic.severity.HINT] = "󰌶 ",
		},
	},
	virtual_text = {
		spacing = 2,
		prefix = "●",
		source = "if_many",
	},
	float = {
		source = "if_many",
		header = "",
		prefix = "",
	},
})

-- Load blink before any server starts, or the first one misses its capabilities.
vim.api.nvim_create_autocmd({ "BufReadPre", "BufNewFile" }, {
	once = true,
	desc = "Enable LSP servers",
	callback = function()
		local ok, blink = pcall(require, "blink.cmp")
		if ok then
			vim.lsp.config("*", { capabilities = blink.get_lsp_capabilities(nil, true) })
		end

		vim.lsp.enable(servers)
	end,
})

-- One group per client and buffer, so a restart doesn't add duplicates.
local function augroup_name(client_id, bufnr)
	return ("user_lsp_%d_%d"):format(client_id, bufnr)
end

local function on_attach(client, bufnr)
	local group = vim.api.nvim_create_augroup(augroup_name(client.id, bufnr), { clear = true })

	local function map(lhs, rhs, desc, method, modes)
		if not method or client:supports_method(method, bufnr) then
			vim.keymap.set(modes or "n", lhs, rhs, { buf = bufnr, silent = true, desc = desc })
		end
	end

	-- stylua: ignore start
	map("gd", "<cmd>FzfLua lsp_definitions jump1=true<cr>",  "(LSP) Definition",      "textDocument/definition")
	map("gD", "<cmd>FzfLua lsp_definitions jump1=false<cr>", "(LSP) Peek definition", "textDocument/definition")
	map("gy", "<cmd>FzfLua lsp_typedefs<cr>",                "(LSP) Type definition", "textDocument/typeDefinition")
	map("gi", "<cmd>FzfLua lsp_implementations<cr>",         "(LSP) Implementation",  "textDocument/implementation")
	map("gr", "<cmd>FzfLua lsp_references<cr>",              "(LSP) References",      "textDocument/references")
	map("K",  vim.lsp.buf.hover,                             "(LSP) Hover",           "textDocument/hover")
	map("gk", vim.lsp.buf.signature_help,                    "(LSP) Signature help",  "textDocument/signatureHelp")

	map("<leader>ci", "<cmd>FzfLua lsp_incoming_calls<cr>", "(LSP) Incoming calls", "callHierarchy/incomingCalls")
	map("<leader>co", "<cmd>FzfLua lsp_outgoing_calls<cr>", "(LSP) Outgoing calls", "callHierarchy/outgoingCalls")
	map("<leader>ca", "<cmd>FzfLua lsp_code_actions<cr>",   "(LSP) Code action",    "textDocument/codeAction", { "n", "x" })
	map("<leader>cr", vim.lsp.buf.rename,                   "(LSP) Rename symbol",  "textDocument/rename")
	map("<leader>cx", vim.lsp.codelens.run,                 "(LSP) Run code lens",  "textDocument/codeLens")

	map("<leader>fs", "<cmd>FzfLua lsp_document_symbols<cr>",       "(LSP) Document symbols",  "textDocument/documentSymbol")
	map("<leader>fS", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", "(LSP) Workspace symbols", "workspace/symbol")
	-- stylua: ignore end

	if client:supports_method("textDocument/documentHighlight", bufnr) then
		vim.api.nvim_create_autocmd({ "CursorHold", "InsertLeave" }, {
			group = group,
			buf = bufnr,
			desc = "Highlight references under the cursor",
			callback = vim.lsp.buf.document_highlight,
		})
		vim.api.nvim_create_autocmd({ "CursorMoved", "InsertEnter", "BufLeave" }, {
			group = group,
			buf = bufnr,
			desc = "Clear reference highlights",
			callback = vim.lsp.buf.clear_references,
		})
	end

	if client:supports_method("textDocument/inlayHint", bufnr) then
		if vim.g.inlay_hints == nil then
			vim.g.inlay_hints = true
		end
		local function refresh()
			if not vim.api.nvim_buf_is_valid(bufnr) then
				return
			end
			local insert = vim.startswith(vim.api.nvim_get_mode().mode, "i")
			vim.lsp.inlay_hint.enable(vim.g.inlay_hints and not insert, { bufnr = bufnr })
		end
		-- Slight delay: hints sometimes don't render on the very first attach.
		vim.defer_fn(refresh, 200)

		vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
			group = group,
			buf = bufnr,
			desc = "Hide inlay hints while typing",
			callback = refresh,
		})
		map("<leader>th", function()
			vim.g.inlay_hints = not vim.g.inlay_hints
			refresh()
		end, "(LSP) Toggle inlay hints")
	end

	if client.name ~= "vtsls" then
		return
	end

	local function exec(command, arguments, on_result)
		client:exec_cmd({ command = command, arguments = arguments }, { bufnr = bufnr }, on_result)
	end

	local function code_action(kind)
		return function()
			vim.lsp.buf.code_action({ context = { only = { kind }, diagnostics = {} }, apply = true })
		end
	end

	-- Skip `.d.ts` stubs, falling back to the normal definition.
	map("gd", function()
		local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
		exec("typescript.goToSourceDefinition", { params.textDocument.uri, params.position }, function(err, result)
			if err or type(result) ~= "table" or vim.tbl_isempty(result) then
				require("fzf-lua").lsp_definitions({ jump1 = true })
				return
			end
			vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
		end)
	end, "(TS) Goto source definition")

	map("gR", function()
		exec("typescript.findAllFileReferences", { vim.uri.from_buf(bufnr) }, function(err, result)
			if err or type(result) ~= "table" or vim.tbl_isempty(result) then
				vim.notify("vtsls: no file references found", vim.log.levels.WARN)
				return
			end
			local items = vim.lsp.util.locations_to_items(result, client.offset_encoding)
			vim.fn.setqflist({}, " ", { title = "TS File References", items = items })
			vim.cmd("botright copen")
		end)
	end, "(TS) File references -> quickfix")

	map("<leader>cO", code_action("source.organizeImports"), "(TS) Organize imports")
	map("<leader>cM", code_action("source.addMissingImports.ts"), "(TS) Add missing imports")
	map("<leader>cu", code_action("source.removeUnused.ts"), "(TS) Remove unused")
	map("<leader>cF", code_action("source.fixAll.ts"), "(TS) Fix all")
	map("<leader>cV", function()
		exec("typescript.selectTypeScriptVersion", nil)
	end, "(TS) Select TS version")
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
	desc = "Set up LSP keymaps and buffer-local behaviour",
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client then
			on_attach(client, args.buf)
		end
	end,
})

vim.api.nvim_create_autocmd("LspDetach", {
	group = vim.api.nvim_create_augroup("user_lsp_detach", { clear = true }),
	desc = "Remove the autocommands on_attach added for this client",
	callback = function(args)
		pcall(vim.api.nvim_del_augroup_by_name, augroup_name(args.data.client_id, args.buf))
	end,
})
