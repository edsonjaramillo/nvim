---@type snippets.Snippet[]
return {
	{
		prefix = "package",
		desc = "base package.json",
		-- body is a function so the directory name is resolved when the item is built
		body = function()
			local name = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
			return table.concat({
				"{",
				[["\$schema": "https://json.schemastore.org/package.json",]],
				([["name": "%s",]]):format(name),
				[["version": "0.0.0",]],
				[["type": "module",]],
				[["private": true,]],
				[["dependencies": {$1},]],
				[["devDependencies": {$2}]],
				"}",
			}, "\n")
		end,
	},
}
