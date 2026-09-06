return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function ()
	require('nvim-treesitter').setup {
	  -- Directory to install parsers and queries to (prepended to `runtimepath` to have priority)
	  install_dir = vim.fn.stdpath('data') .. '/site'
	}

	require('nvim-treesitter').install { 'rust', 'javascript', 'typescript', 'lua' }

	vim.api.nvim_create_autocmd('FileType', {
	  pattern = { "javascript", "typescript", "lua", "rust", },
	  callback = function() vim.treesitter.start() end,
	})
  end
}
