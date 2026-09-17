return {
	"neovim/nvim-lspconfig",
	dependencies = {
		"mason-org/mason.nvim",
		"mason-org/mason-lspconfig.nvim",
		"hrsh7th/cmp-nvim-lsp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-path",
		"hrsh7th/cmp-cmdline",
		"hrsh7th/nvim-cmp",
		"L3MON4D3/LuaSnip",
		"saadparwaiz1/cmp_luasnip",
		"j-hui/fidget.nvim",
	},

	config = function()
		local cmp = require("cmp")

		local cmp_autopairs = require("nvim-autopairs.completion.cmp")
		cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())

		local capabilities = require("cmp_nvim_lsp").default_capabilities()

		require("fidget").setup({})
		require("mason").setup({})

		-- mason-lspconfig v2 dropped `handlers`; per-server config now goes
		-- through vim.lsp.config and servers are auto-enabled once installed.
		vim.lsp.config("*", { capabilities = capabilities })

		vim.lsp.config("lua_ls", {
			settings = {
				Lua = {
					runtime = { version = "LuaJIT" },
					diagnostics = { globals = { "vim" } },
					workspace = {
						library = vim.api.nvim_get_runtime_file("", true),
						checkThirdParty = false,
					},
					format = {
						enable = true,
						defaultConfig = {
							indent_style = "space",
							indent_size = "2",
						},
					},
				},
			},
		})

		vim.lsp.config("vtsls", {
			settings = {
				typescript = {
					-- Big pnpm monorepos blow through the default heap.
					tsserver = { maxTsServerMemory = 8192 },
					updateImportsOnFileMove = { enabled = "always" },
					preferences = {
						importModuleSpecifier = "non-relative",
						-- Offer completions for anything in the workspace's
						-- package.json deps, not just already-imported modules.
						includePackageJsonAutoImports = "auto",
					},
					inlayHints = {
						parameterNames = { enabled = "literals" },
						variableTypes = { enabled = true },
						propertyDeclarationTypes = { enabled = true },
						functionLikeReturnTypes = { enabled = true },
					},
				},
				vtsls = {
					-- Pull in .js/.ts files that aren't in any tsconfig include.
					autoUseWorkspaceTsdk = true,
					experimental = {
						completion = { enableServerSideFuzzyMatch = true },
					},
				},
			},
		})

		vim.lsp.config("zls", {
			settings = {
				zls = {
					enable_inlay_hints = true,
					enable_snippets = true,
					warn_style = true,
				},
			},
		})
		vim.g.zig_fmt_parse_errors = 0
		vim.g.zig_fmt_autosave = 0

		require("mason-lspconfig").setup({
			ensure_installed = {
				"lua_ls",
				"rust_analyzer",
				"vtsls",
				"jsonls",
			},
		})

		vim.api.nvim_create_autocmd("LspAttach", {
			callback = function(event)
				local function map(keys, fn, desc)
					vim.keymap.set("n", keys, fn, { buffer = event.buf, desc = "LSP: " .. desc })
				end

				map("gd", vim.lsp.buf.definition, "goto definition")
				map("gD", vim.lsp.buf.declaration, "goto declaration")
				map("gi", vim.lsp.buf.implementation, "goto implementation")
				map("gr", vim.lsp.buf.references, "references")
				map("gt", vim.lsp.buf.type_definition, "type definition")
				map("K", vim.lsp.buf.hover, "hover docs")
				map("<leader>rn", vim.lsp.buf.rename, "rename")
				map("<leader>ca", vim.lsp.buf.code_action, "code action")
				map("<leader>e", vim.diagnostic.open_float, "line diagnostics")
				map("[d", function()
					vim.diagnostic.jump({ count = -1 })
				end, "prev diagnostic")
				map("]d", function()
					vim.diagnostic.jump({ count = 1 })
				end, "next diagnostic")
			end,
		})

		local cmp_select = { behavior = cmp.SelectBehavior.Select }

		cmp.setup({
			snippet = {
				expand = function(args)
					require("luasnip").lsp_expand(args.body)
				end,
			},
			mapping = cmp.mapping.preset.insert({
				["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
				["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
				["<C-y>"] = cmp.mapping.confirm({ select = true }),
				["<C-Space>"] = cmp.mapping.complete(),
			}),
			sources = cmp.config.sources({
				{ name = "nvim_lsp" },
				{ name = "luasnip" },
				{ name = "path" },
			}, {
				{ name = "buffer" },
				{ name = "path" },
			}),
		})

		vim.diagnostic.config({
			virtual_text = true,
			severity_sort = true,
			float = {
				focusable = false,
				style = "minimal",
				border = "rounded",
				source = true,
				header = "",
				prefix = "",
			},
		})
	end,
}
