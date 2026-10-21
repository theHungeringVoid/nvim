-- requires https://github.com/NathanSnail/noita_xml_xsd and https://github.com/NathanSnail/AutoLuaAPI/tree/master
local servers = {
	lua_ls = {
		-- cmd = {...},
		-- filetypes { ...},
		-- capabilities = {},
		settings = {
			Lua = {
				runtime = { version = 'LuaJIT' },
				workspace = {
					ignoreSubmodules = false,
					checkThirdParty = false,
					library = {
						'~/Documents/code/AutoLuaAPI/out.lua',
					},
				},
				completion = {
					callSnippet = 'Replace',
					autoRequire = true,
				},
			},
		},
	},
	lemminx = {
		settings = {
			xml = {
				fileAssociations = {
					{
						systemId = '/home/modder/Documents/code/noita_xml_dtd/out/merged.xsd', -- path must be absolute
						pattern = '**/*.xml',
					},
					{
						systemId = '/home/modder/Documents/code/noita_xml_dtd/out/mod.xsd',
						pattern = '**/mod.xml',
					},
				},
			},
		},
	},
}
for k, v in pairs(servers) do
	vim.lsp.config[k] = v
end
