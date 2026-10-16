return {
	'nvim-treesitter/nvim-treesitter',
	lazy = false,
	build = ':TSUpdate',
	config = function()
		require('nvim-treesitter').setup({
			-- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
			install_dir = vim.fn.stdpath('data') .. '/site',
		})

		require('nvim-treesitter').install({ 'rust', 'javascript', 'typescript', 'lua' })

		vim.api.nvim_create_autocmd('FileType', {
			callback = function(args)
				if vim.bo[args.buf].buftype ~= '' then
					return
				end
				local lang = vim.treesitter.language.get_lang(args.match) or args.match

				if vim.treesitter.language.add(lang) then
					vim.treesitter.start()
				else
					pcall(function()
						require('nvim-treesitter').install({ lang })
					end)
				end
			end,
		})
	end,
}
