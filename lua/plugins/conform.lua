-- Look upward from the buffer for a marker file; nil if the repo doesn't have one.
local function has_config(bufnr, patterns)
	local found = vim.fs.find(patterns, {
		upward = true,
		path = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)),
		stop = vim.uv.os_homedir(),
	})
	return found[1] ~= nil
end

-- Repos configured for oxc get oxfmt/oxlint; everything else falls back to prettier.
local function js_formatters(bufnr)
	if has_config(bufnr, { ".oxlintrc.json", "oxlint.json", ".oxfmtrc.json", "oxfmt.json" }) then
		return { "oxlint", "oxfmt" }
	end
	return { "prettier" }
end

return {
	"stevearc/conform.nvim",
	opts = {},
	config = function()
		local util = require("conform.util")

		-- Prefer the repo's own binary over whatever happens to be on $PATH.
		local function local_bin(name)
			return util.find_executable({ "node_modules/.bin/" .. name }, name)
		end

		require("conform").setup({
			format_on_save = {
				timeout_ms = 5000,
				lsp_format = "fallback",
			},
			formatters_by_ft = {
				c = { "clang-format" },
				cpp = { "clang-format" },
				lua = { "stylua" },
				go = { "gofmt" },
				odin = { "odinfmt" },
				javascript = js_formatters,
				javascriptreact = js_formatters,
				typescript = js_formatters,
				typescriptreact = js_formatters,
				json = { "prettier" },
				elixir = { "mix" },
			},
			formatters = {
				["clang-format"] = {
					prepend_args = { "-style=file", "-fallback-style=LLVM" },
				},
				-- Both run on a temp file rather than stdin, and from the repo
				-- root, so they pick up the repo's rc file.
				oxfmt = {
					command = local_bin("oxfmt"),
					args = { "$FILENAME" },
					stdin = false,
					cwd = util.root_file({ ".oxfmtrc.json", "oxfmt.json", "package.json" }),
				},
				oxlint = {
					command = local_bin("oxlint"),
					args = { "--fix", "$FILENAME" },
					stdin = false,
					cwd = util.root_file({ ".oxlintrc.json", "oxlint.json", "package.json" }),
					-- Exits 1 when findings remain unfixed; that isn't a format failure.
					exit_codes = { 0, 1 },
				},
			},
		})

		vim.keymap.set("n", "<leader>f", function()
			require("conform").format({ bufnr = 0 })
		end)
	end,
}
