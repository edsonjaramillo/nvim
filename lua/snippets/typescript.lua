---@type snippets.Snippet[]
return {
	{
		prefix = "_taggederror",
		desc = "Effect Schema.TaggedError (branded)",
		body = [[
class ${1:MyError} extends Schema.TaggedError<${1}, { readonly brand: unique symbol }>()(
  "${1}",
  {${2}},
) {}$0]],
	},
}
