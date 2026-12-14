---@brief
--- TypeScript language server that picks the best project-local server, in order:
---
---   1. @effect/tsgo  -> `effect-tsgo tsrs --lsp --stdio` if tsrs is also installed,
---                       else `effect-tsgo tsc --lsp --stdio` (Effect-patched native tsc)
---   2. tsrs          -> `tsrs --lsp --stdio`
---   3. tsc (>= 7)    -> `tsc --lsp --stdio` (native TypeScript only; older tsc has no --lsp)
---
--- Only binaries in node_modules/.bin are considered (searched upward from the file, so
--- hoisted monorepo installs work). There is no global fallback.
--- Based on nvim-lspconfig's lsp/tsc.lua (root detection + Deno guard).

local Candidate = {
	effect = "effect-tsgo",
	tsrs = "tsrs",
	tsc = "tsc",
}

---@class TsServerChoice
---@field cmd string[]
---@field root string

local choice_cache = {} ---@type table<string, TsServerChoice>
local tsc_native_cache = {} ---@type table<string, boolean>
local notified = {} ---@type table<string, boolean>

--- Nearest node_modules/.bin/<name> walking up from `start`.
---@param start string
---@param name string
---@return string? bin, string? dir directory containing node_modules
local function find_local_bin(start, name)
	for dir in vim.fs.parents(start) do
		local bin = vim.fs.joinpath(dir, "node_modules/.bin", name)
		if vim.fn.executable(bin) == 1 then
			return bin, dir
		end
	end
end

--- Only TypeScript >= 7 (native) supports `--lsp`.
---@param bin string
---@return boolean
local function is_native_tsc(bin)
	if tsc_native_cache[bin] == nil then
		local out = vim.system({ bin, "--version" }, { text = true }):wait()
		local version = vim.version.parse(out.stdout or "", { strict = false })
		tsc_native_cache[bin] = out.code == 0 and version ~= nil and version.major >= 7
	end
	return tsc_native_cache[bin]
end

--- Deepest of the given directories (closest to the file).
---@param ... string?
---@return string
local function deepest(...)
	local best
	for _, dir in pairs({ ... }) do
		if not best or #dir > #best then
			best = dir
		end
	end
	return best
end

---@param file string
---@return TsServerChoice?
local function choose(file)
	local effect, effect_dir = find_local_bin(file, Candidate.effect)
	local tsrs, tsrs_dir = find_local_bin(file, Candidate.tsrs)

	if effect then
		if tsrs then
			return {
				cmd = { effect, "tsrs", "--lsp", "--stdio" },
				root = deepest(effect_dir, tsrs_dir),
			}
		end
		return { cmd = { effect, "tsc", "--lsp", "--stdio" }, root = effect_dir }
	end

	if tsrs then
		return { cmd = { tsrs, "--lsp", "--stdio" }, root = tsrs_dir }
	end

	local tsc, tsc_dir = find_local_bin(file, Candidate.tsc)
	if tsc and is_native_tsc(tsc) then
		return { cmd = { tsc, "--lsp", "--stdio" }, root = tsc_dir }
	end
end

---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local root = (config or {}).root_dir
		local choice = choice_cache[root]
		return vim.lsp.rpc.start(choice.cmd, dispatchers, { cwd = root })
	end,
	filetypes = {
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
	},
	root_dir = function(bufnr, on_dir)
		local file = vim.api.nvim_buf_get_name(bufnr)
		if file == "" then
			return
		end

		-- Deno guard (from lspconfig tsc.lua): let denols handle Deno files.
		local project_root = vim.fs.root(bufnr, {
			{ "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" },
			".git",
		})
		local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
		local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
		if deno_lock_root and (not project_root or #deno_lock_root > #project_root) then
			return
		end
		if deno_root and (not project_root or #deno_root >= #project_root) then
			return
		end

		local choice = choose(file)
		if not choice then
			local key = project_root or vim.fn.getcwd()
			if not notified[key] then
				notified[key] = true
				vim.notify(
					("typescript: no @effect/tsgo, tsrs or tsc >= 7 in node_modules for %s"):format(
						key
					),
					vim.log.levels.INFO
				)
			end
			return
		end

		-- Root is the package that owns the chosen binaries, so packages with different
		-- toolchains (e.g. isolated installs in a monorepo) get their own server.
		choice_cache[choice.root] = choice
		on_dir(choice.root)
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
