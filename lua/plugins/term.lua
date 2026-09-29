return {
	'akinsho/toggleterm.nvim',
	config = function()
		require('toggleterm').setup({
			open_mapping = [[<c-\>]],
			hide_numbers = false,
			direction = 'float',
		})
	end,
}
