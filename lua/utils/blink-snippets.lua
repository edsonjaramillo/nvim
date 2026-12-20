--- Blink source serving snippets from lua/snippets/<filetype>.lua via vim.snippet.
---@class snippets.Snippet
---@field prefix string
---@field desc? string
---@field body string|fun(): string
---@field when? fun(): boolean only offer the snippet when this returns true

---@type blink.cmp.Source
local M = {}

function M.new()
	return setmetatable({}, { __index = M })
end

---@param ft string
---@return snippets.Snippet[]
local function load(ft)
	local ok, list = pcall(require, "snippets." .. ft)
	return ok and list or {}
end

function M:enabled()
	return #load(vim.bo.filetype) > 0
end

function M:get_completions(_, callback)
	local items = {}
	for _, s in ipairs(load(vim.bo.filetype)) do
		if not s.when or s.when() then
			local text = type(s.body) == "function" and s.body() or s.body
			items[#items + 1] = {
				label = s.prefix,
				kind = require("blink.cmp.types").CompletionItemKind.Snippet,
				insertText = text,
				insertTextFormat = vim.lsp.protocol.InsertTextFormat.Snippet,
				detail = s.desc,
				documentation = { kind = "markdown", value = "```\n" .. text .. "\n```" },
			}
		end
	end
	callback({ items = items, is_incomplete_backward = false, is_incomplete_forward = false })
	return function() end
end

return M
