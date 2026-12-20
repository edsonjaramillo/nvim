-- ######### INSTALLATION #########
vim.pack.add({
	{ src = "https://github.com/neovim/nvim-lspconfig" },
})

-- ######### CONFIG #########
vim.lsp.config("tailwindcss", {
	settings = {
		tailwindCSS = {
			classFunctions = { "cva", "cx", "cn" },
		},
	},
})

vim.lsp.config("oxlint", {
	settings = {
		typeAware = true,
		disableNestedConfig = true,
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			runtime = {
				version = "LuaJIT",
			},
			workspace = {
				checkThirdParty = false,
			},
		},
	},
})

vim.lsp.enable({
	"bashls",
	"clangd",
	"emmet_language_server",
	"eslint",
	"golangci_lint_ls",
	"gopls",
	"jsonls",
	"lua_ls",
	"marksman",
	"nil_ls",
	"oxlint",
	"tailwindcss",
	"taplo",
	"typescript",
	"ty",
	"yamlls",
})

vim.diagnostic.config({
	virtual_text = true,
	underline = false,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = true,
	},
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = "󰅚 ",
			[vim.diagnostic.severity.WARN] = "󰀪 ",
			[vim.diagnostic.severity.INFO] = "󰋽 ",
			[vim.diagnostic.severity.HINT] = "󰌶 ",
		},
		numhl = {
			[vim.diagnostic.severity.ERROR] = "ErrorMsg",
			[vim.diagnostic.severity.WARN] = "WarningMsg",
		},
	},
})

-- ######### KEYMAPS #########
local snacks = require("snacks")
local wk = require("which-key")

wk.add({
	mode = "n",
	{
		"<leader>l",
		group = "LSP",
	},
	{
		"<leader>lR",
		"<cmd>LspRestart<cr>",
		desc = "Restart LSP",
	},
	{
		"<leader>ld",
		function()
			snacks.picker.diagnostics_buffer()
		end,
		desc = "Diagnostics",
	},
	{
		"<leader>lD",
		function()
			local diagnostics = vim.diagnostic.get(0)

			table.sort(diagnostics, function(a, b)
				if a.lnum == b.lnum then
					return a.col < b.col
				end
				return a.lnum < b.lnum
			end)

			local filename = vim.fn.expand("%:p")
			local cwd = vim.fn.getcwd()
			if filename:sub(1, #cwd + 1) == cwd .. "/" then
				filename = filename:sub(#cwd + 2)
			end

			local lines = {}
			for _, diagnostic in ipairs(diagnostics) do
				local location =
					string.format("%s:%d:%d", filename, diagnostic.lnum + 1, diagnostic.col + 1)
				local source = diagnostic.source and (diagnostic.source .. ": ") or ""
				table.insert(lines, string.format("%s %s%s", location, source, diagnostic.message))
			end

			vim.fn.setreg("+", table.concat(lines, "\n"))
			vim.notify(string.format("Copied %d diagnostic(s) to the clipboard", #lines))
		end,
		desc = "Diagnostics Copy",
	},
	{
		"<leader>lu",
		function()
			snacks.picker.lsp_references()
		end,
		desc = "References (usages)",
	},
	{
		"<leader>lr",
		vim.lsp.buf.rename,
		desc = "Rename",
	},
	{
		"<leader>lc",
		function()
			vim.lsp.buf.code_action()
		end,
		desc = "Code Actions",
		mode = { "n", "x" },
	},
	{
		"<leader>lq",
		function()
			vim.lsp.buf.code_action({ context = { only = { "quickfix" } } })
		end,
		desc = "Quick Fixes",
		mode = { "n", "x" },
	},
	{
		"<leader>le",
		function()
			-- @effect/tsgo refactors: asyncAwaitToGen/Fn, effectGenToFn, togglePipeStyle,
			-- wrapWithPipe, typeToEffectSchema(Class), layerMagic, ...
			vim.lsp.buf.code_action({ context = { only = { "refactor.rewrite.effect" } } })
		end,
		desc = "Effect Refactors",
		mode = { "n", "x" },
	},
	{
		"<leader>lo",
		function()
			vim.lsp.buf.code_action({
				context = { only = { "source.organizeImports" } },
				apply = true,
			})
		end,
		desc = "Organize Imports",
	},
	{
		"<leader>lx",
		function()
			vim.lsp.buf.code_action({
				context = { only = { "source.removeUnusedImports" } },
				apply = true,
			})
		end,
		desc = "Remove Unused Imports",
	},
	{
		"<leader>lF",
		function()
			-- Applies safe oxlint fixes (incl. effecttsgo/* rules) for the buffer.
			vim.lsp.buf.code_action({ context = { only = { "source.fixAll.oxc" } }, apply = true })
		end,
		desc = "Fix All (oxlint)",
	},
	{
		"K",
		function()
			vim.lsp.buf.hover({ focusable = false })
		end,
		desc = "Hover",
	},
})
