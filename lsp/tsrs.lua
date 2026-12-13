---@brief
--- tsrs (https://github.com/oxc-project/tsrs): Rust port of the TypeScript 7 compiler + language server.
---
--- Attaches only to projects that have tsrs installed locally (node_modules/.bin/tsrs,
--- searched upward from the file so monorepos with a hoisted tsrs work). No global fallback.
--- Root detection (nearest lockfile, then .git) follows nvim-lspconfig's lsp/tsc.lua.

local cmd_cache = {} ---@type table<string, string[]>
local notified = {} ---@type table<string, boolean>

--- Nearest project-local tsrs command, walking up from the buffer's file.
--- Prefers the Effect-patched tsrs (`effect-tsgo tsrs`) when @effect/tsgo is installed.
---@param bufnr integer
---@return string[]?
local function find_local_tsrs(bufnr)
	local file = vim.api.nvim_buf_get_name(bufnr)
	if file == "" then
		return nil
	end
	for dir in vim.fs.parents(file) do
		local effect = vim.fs.joinpath(dir, "node_modules/.bin/effect-tsgo")
		if vim.fn.executable(effect) == 1 then
			return { effect, "tsrs" }
		end
		local bin = vim.fs.joinpath(dir, "node_modules/.bin/tsrs")
		if vim.fn.executable(bin) == 1 then
			return { bin }
		end
	end
end

---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local cmd = vim.list_extend(vim.deepcopy(cmd_cache[(config or {}).root_dir]), { "--lsp", "--stdio" })
		return vim.lsp.rpc.start(cmd, dispatchers)
	end,
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	root_dir = function(bufnr, on_dir)
		local root = vim.fs.root(bufnr, {
			{ "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" },
			".git",
		}) or vim.fn.getcwd()

		local cmd = find_local_tsrs(bufnr)
		if not cmd then
			-- Not migrated yet: no TS server here. Tell once per project.
			if not notified[root] then
				notified[root] = true
				vim.notify(
					("tsrs: not installed in %s (add it with e.g. `bun add -d tsrs`)"):format(root),
					vim.log.levels.INFO
				)
			end
			return
		end

		cmd_cache[root] = cmd
		on_dir(root)
	end,
	settings = {
		["js/ts"] = {
			inlayHints = {
				parameterNames = {
					enabled = "literals",
					suppressWhenArgumentMatchesName = true,
				},
				parameterTypes = { enabled = true },
				variableTypes = { enabled = true },
				propertyDeclarationTypes = { enabled = true },
				functionLikeReturnTypes = { enabled = true },
				enumMemberValues = { enabled = true },
			},
			referencesCodeLens = {
				enabled = true,
				showOnAllFunctions = true,
			},
			implementationsCodeLens = {
				enabled = true,
				showOnInterfaceMethods = true,
				showOnAllClassMethods = true,
			},
		},
	},
}
