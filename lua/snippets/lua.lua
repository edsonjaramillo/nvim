---@type snippets.Snippet[]

return {
	{ prefix = "module", desc = "module scaffold", body = "local M = {}\n\n$1\n\nreturn M" },
	{
		prefix = "modulefunction",
		desc = "module function scaffold",
		body = "function M.${1:function_name}(${2:args})\n\t$0\nend",
	},
	{
		prefix = "modulevariable",
		desc = "module variable scaffold",
		body = "M.${1:variable_name} = ${2:value}",
	},
	{
		prefix = "vimpackadd",
		desc = "vim.pack.add scaffold",
		body = 'vim.pack.add({\n\t{ src = "https://github.com/${1:owner}/${2:plugin}" },\n\t$0\n})',
	},
	{
		prefix = "vimpacksrc",
		desc = "vim.pack source entry",
		body = '{ src = "https://github.com/${1:owner}/${2:plugin}" },',
	},
	{
		prefix = "installationheader",
		desc = "installation section header",
		body = "-- ######### INSTALLATION #########",
	},
	{
		prefix = "configheader",
		desc = "config section header",
		body = "-- ######### CONFIG #########",
	},
	{
		prefix = "keymapsheader",
		desc = "keymaps section header",
		body = "-- ######### KEYMAPS #########",
	},
}
