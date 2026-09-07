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
            callback = function(args)
                if vim.bo[args.buf].buftype ~= "" then
                    return
                end
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end
                require("nvim-treesitter").install({ lang })
                vim.treesitter.start() 
            end,
        })
    end
}
