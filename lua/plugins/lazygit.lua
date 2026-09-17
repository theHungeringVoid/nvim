return {
    "kdheepak/lazygit.nvim",
    lazy = true,
    cmd = {
        "LazyGit",
        "LazyGitConfig",
        "LazyGitCurrentFile",
        "LazyGitFilter",
        "LazyGitFilterCurrentFile",
    },
    dependencies = {
        "nvim-lua/plenary.nvim",
    },
    init = function()
        vim.g.lazygit_config_file_path = vim.fn.stdpath("config") .. "/plugins/lazygit.yml"

        -- lazygit derives its edit preset from $EDITOR, so `o`/`e` open neovim.
        vim.env.EDITOR = "nvim"

        -- `ctrl+t` runs `git difftool`, which errors unless a tool is set.
        vim.env.GIT_CONFIG_COUNT = "2"
        vim.env.GIT_CONFIG_KEY_0 = "diff.tool"
        vim.env.GIT_CONFIG_VALUE_0 = "nvimdiff"
        vim.env.GIT_CONFIG_KEY_1 = "difftool.prompt"
        vim.env.GIT_CONFIG_VALUE_1 = "false"
    end,
    keys = {
        { "<leader>lg", "<cmd>LazyGit<cr>", desc = "LazyGit" },
    },
}
