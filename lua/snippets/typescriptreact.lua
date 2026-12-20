---@type snippets.Snippet[]
local snippets = {
	{
		prefix = "_rfcepropstype",
		desc = "react component with props (type)",
		body = "type ${1}Props = {};\n\nexport function ${1}({}: ${1}Props) {\n  return <div>${2}</div>;\n}",
	},
	{
		prefix = "_rfcepropsinterface",
		desc = "react component with props (interface)",
		body = "interface ${1}Props {}\n\nexport function ${1}({}: ${1}Props) {\n  return <div>${2}</div>;\n}",
	},
	{
		prefix = "_rfce",
		desc = "react component",
		body = "export function ${1}() {\n  return <div>${2}</div>;\n}",
	},
	{
		prefix = "useeffecthookasync",
		desc = "React useEffectHook Async",
		body = "useEffect(() => {(async () => {$1})();\n}, []);",
	},
	{
		prefix = "_prejson",
		desc = "pre tag with json",
		body = "<pre>{JSON.stringify(${1:Array}, null, 2)}</pre>",
	},
	{
		prefix = "_externalatag",
		desc = "a tag external props",
		body = "rel='noopener nofollow noreferrer external'\ntarget='_blank'",
	},
}

-- TSX also gets the TypeScript (Effect) snippets.
return vim.list_extend(snippets, require("snippets.typescript"))
