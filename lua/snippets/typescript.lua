--- Effect v4 snippets. Only offered in projects that have `effect` in node_modules.
--- Bodies follow the @effect/tsgo strict preset (branded Schema classes, Effect.fn spans).

local effect_roots = {} ---@type table<string, boolean>

---@return boolean
local function has_effect()
	local file = vim.api.nvim_buf_get_name(0)
	local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
	if effect_roots[dir] == nil then
		effect_roots[dir] = #vim.fs.find("node_modules/effect/package.json", {
			path = dir,
			upward = true,
			limit = 1,
		}) > 0
	end
	return effect_roots[dir]
end

--- Key prefix matching the effecttsgo/deterministic-keys "default" pattern:
--- `<package name>/<path from package root, minus src/ and extension>`.
---@return string
local function key_prefix()
	local file = vim.api.nvim_buf_get_name(0)
	local pkg = file ~= ""
		and vim.fs.find("package.json", { path = vim.fs.dirname(file), upward = true })[1]
	if not pkg then
		return "app"
	end
	local ok, json = pcall(vim.json.decode, table.concat(vim.fn.readfile(pkg), "\n"))
	local name = ok and type(json) == "table" and json.name or vim.fs.basename(vim.fs.dirname(pkg))
	local rel = vim.fs.relpath(vim.fs.dirname(pkg), file) or ""
	rel = rel:gsub("^src/", ""):gsub("%.[^./]+$", "")
	return rel ~= "" and (name .. "/" .. rel) or name
end

---@type snippets.Snippet[]
local snippets = {
	-- ######### EFFECT #########
	{
		prefix = "egen",
		desc = "Effect.gen",
		body = "Effect.gen(function* () {\n\t$0\n})",
	},
	{
		prefix = "econst",
		desc = "export const = Effect.gen",
		body = "export const ${1:program} = Effect.gen(function* () {\n\t$0\n});",
	},
	{
		prefix = "efn",
		desc = "Effect.fn with span name",
		body = 'export const ${1:name} = Effect.fn("${1}")(function* (${2}) {\n\t$0\n});',
	},
	{
		prefix = "efnu",
		desc = "Effect.fnUntraced",
		body = "const ${1:name} = Effect.fnUntraced(function* (${2}) {\n\t$0\n});",
	},
	{
		prefix = "ey",
		desc = "const x = yield* ...",
		body = "const ${1:value} = yield* ${0}",
	},
	{
		prefix = "epipe",
		desc = ".pipe(...)",
		body = ".pipe(\n\t$0\n)",
	},
	{
		prefix = "etry",
		desc = "Effect.tryPromise with typed error",
		body = "Effect.tryPromise({\n\ttry: (signal) => ${1:fetch(url, { signal \\})},\n\tcatch: (cause) => ${2:RequestError}.make({ cause }),\n})",
	},
	{
		prefix = "ecatchtags",
		desc = "Effect.catchTags",
		body = "Effect.catchTags({\n\t${1:NotFound}: (${2:error}) => ${0:Effect.void},\n})",
	},
	{
		prefix = "elog",
		desc = "yield* Effect.log",
		body = "yield* Effect.log${1|Info,Debug,Warning,Error|}(${0})",
	},

	-- ######### SERVICES / LAYERS #########
	{
		prefix = "eservice",
		desc = "Context.Service class + shape",
		body = function()
			return 'export interface ${1:Name}Shape {\n\treadonly ${2:get}: (${3:id: string}) => Effect.Effect<${4:void}>;\n}\n\nexport class ${1} extends Context.Service<${1}, ${1}Shape>()("'
				.. key_prefix()
				.. '/${1}") {}'
		end,
	},
	{
		prefix = "eservicemake",
		desc = "Context.Service with make + layer",
		body = function()
			return 'export class ${1:Name} extends Context.Service<${1}>()("'
				.. key_prefix()
				.. '/${1}", {\n\tmake: Effect.gen(function* () {\n\t\t$0\n\t\treturn {};\n\t}),\n}) {}\n\nexport const ${1}Layer = Layer.effect(${1}, ${1}.make);'
		end,
	},
	{
		prefix = "elayer",
		desc = "Layer.effect for a service",
		body = "export const ${1:Name}Layer = Layer.effect(\n\t${1},\n\tEffect.gen(function* () {\n\t\t$0\n\t\treturn ${1}.of({});\n\t}),\n);",
	},
	{
		prefix = "elayersucceed",
		desc = "Layer.succeed for a service",
		body = "export const ${1:Name}Test = Layer.succeed(${1}, ${1}.of({\n\t$0\n}));",
	},
	{
		prefix = "emain",
		desc = "BunRuntime.runMain entrypoint",
		body = 'import { BunRuntime } from "@effect/platform-bun";\n\nconst main = Effect.gen(function* () {\n\t$0\n});\n\nBunRuntime.runMain(main.pipe(Effect.provide(${1:MainLayer})));',
	},

	-- ######### SCHEMA / ERRORS #########
	{
		prefix = "eerror",
		desc = "Schema.TaggedError (branded)",
		body = 'export class ${1:NotFound} extends Schema.TaggedError<${1}, { readonly brand: unique symbol }>()(\n\t"${1}",\n\t{ ${2:id}: Schema.${3:String} },\n) {}',
	},
	{
		prefix = "eclass",
		desc = "Schema.Class (branded)",
		body = 'export class ${1:User} extends Schema.Class<${1}, { readonly brand: unique symbol }>("${1}")({\n\t${2:id}: Schema.${3:String},\n}) {}',
	},
	{
		prefix = "estruct",
		desc = "Schema.Struct + type",
		body = "export const ${1:User} = Schema.Struct({\n\t${2:id}: Schema.${3:String},\n});\nexport type ${1} = typeof ${1}.Type;",
	},
	{
		prefix = "edecode",
		desc = "yield* Schema.decodeUnknownEffect",
		body = "const ${1:value} = yield* Schema.${2|decodeUnknownEffect,decodeEffect|}(${3:Schema})(${0:input});",
	},
	{
		prefix = "econfig",
		desc = "yield* Config",
		body = 'const ${1:value} = yield* Config.${2|String,Number,Boolean,Redacted,URL,Port|}("${3:ENV_NAME}");',
	},

	-- ######### MATCH #########
	{
		prefix = "ematch",
		desc = "Match.value + tags + exhaustive",
		body = 'Match.value(${1:value}).pipe(\n\tMatch.tag("${2:A}", (${3:a}) => ${4}),\n\t$0\n\tMatch.exhaustive,\n)',
	},

	-- ######### TESTING (@effect/vitest) #########
	{
		prefix = "eit",
		desc = "it.effect",
		body = 'it.effect("${1:does something}", () =>\n\tEffect.gen(function* () {\n\t\t$0\n\t}),\n);',
	},
	{
		prefix = "elayertest",
		desc = "@effect/vitest layer(...) block",
		body = 'layer(${1:TestLayer})("${2:suite}", (it) => {\n\tit.effect("${3:does something}", () =>\n\t\tEffect.gen(function* () {\n\t\t\t$0\n\t\t}),\n\t);\n});',
	},
}

for _, s in ipairs(snippets) do
	s.when = has_effect
end

return snippets
