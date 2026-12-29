-- ######### INSTALLATION #########

vim.pack.add({
	{ src = "https://github.com/folke/lazydev.nvim" },
	{ src = "https://github.com/DrKJeff16/wezterm-types" },
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("1") },
	{ src = "https://github.com/rafamadriz/friendly-snippets" },
	{ src = "https://github.com/xzbdmw/colorful-menu.nvim" },
})

-- ######### CONFIG #########

local local_plugins = vim.fn.globpath(vim.fn.expand("~/code/plugins"), "*", false, true)

require("lazydev").setup({
	library = vim.list_extend({
		{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
		{ path = "wezterm-types", words = { "wezterm" } },
	}, local_plugins),
})

require("colorful-menu").setup({})

require("blink.cmp").setup({
	sources = {
		default = { "lsp", "path", "snippets", "mysnippets", "buffer" },
		per_filetype = {
			lua = { inherit_defaults = true, "lazydev" },
		},
		providers = {
			lazydev = {
				name = "LazyDev",
				module = "lazydev.integrations.blink",
				score_offset = 100, -- rank lazydev items above plain LSP items
			},
			mysnippets = {
				name = "Snippets",
				module = "utils.blink-snippets",
				score_offset = 50,
			},
			snippets = {
				should_show_items = function(ctx)
					return ctx.trigger.initial_kind ~= "trigger_character"
				end,
			},
		},
	},
	signature = {
		enabled = true,
		window = { border = "rounded" },
	},
	completion = {
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
			window = { border = "rounded" },
		},
		menu = {
			border = "rounded",
			draw = {
				columns = {
					{ "kind_icon" },
					{ "label", gap = 1 },
					{ "kind" },
				},
				components = {
					label = {
						text = function(ctx)
							return require("colorful-menu").blink_components_text(ctx)
						end,
						highlight = function(ctx)
							return require("colorful-menu").blink_components_highlight(ctx)
						end,
					},
				},
			},
		},
		list = { selection = { preselect = false } },
		ghost_text = {
			enabled = true,
			show_without_selection = true,
		},
	},
	cmdline = {
		keymap = { preset = "inherit" },
		completion = {
			menu = { auto_show = true },
			list = { selection = { preselect = false } },
		},
	},
	keymap = {
		preset = "default",
		["<CR>"] = { "accept", "fallback" },
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
		["<UP>"] = { "fallback" },
		["<DOWN>"] = { "fallback" },
	},
	fuzzy = {
		implementation = "prefer_rust_with_warning",
		max_typos = 0, -- fzf-like strictness, no typo tolerance
		-- LSP ranks above snippets, unless a custom snippet is nearly typed out. Tiers:
		--   1. exact match (LSP first)
		--   2. "close" custom snippet: 3+ chars typed and at least half its prefix
		--   3. LSP prefix match       4. snippet/buffer prefix match
		--   5. LSP fuzzy match        6. snippet/buffer fuzzy match
		-- So "e" lists LSP first, "ecla" puts `eclass` on top, and "err" prefers `error`.
		-- blink accepts a function here at runtime, but its type annotation doesn't say so.
		---@diagnostic disable-next-line: assign-type-mismatch
		sorts = function()
			local kw = require("blink.cmp.completion.trigger.context").get_keyword():lower()
			local below_lsp = { mysnippets = true, snippets = true, buffer = true }
			local tiers = {} ---@type table<blink.cmp.CompletionItem, integer>

			local function tier(item)
				if tiers[item] then
					return tiers[item]
				end
				local label = item.label:lower()
				local is_prefix = label:sub(1, #kw) == kw
				local is_close = item.source_id == "mysnippets"
					and is_prefix
					and #kw >= 3
					and #kw * 2 >= #label
				local t = is_close and 0
					or (is_prefix and 1 or 3) + (below_lsp[item.source_id] and 1 or 0)
				tiers[item] = t
				return t
			end

			---@type blink.cmp.SortFunction
			local function by_tier(a, b)
				-- Both exact: LSP wins, even over a "close" snippet.
				if a.exact and b.exact then
					local sa, sb = below_lsp[a.source_id], below_lsp[b.source_id]
					if sa ~= sb then
						return not sa
					end
				end
				local ta, tb = tier(a), tier(b)
				if ta ~= tb then
					return ta < tb
				end
			end
			return { "exact", by_tier, "score", "sort_text" }
		end,
	},
})
