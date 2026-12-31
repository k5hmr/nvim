local on_attach = require("util.lsp").on_attach
local diagnostic_signs = require("util.icons").diagnostic_signs

local config = function()
	require("neoconf").setup({})
	local cmp_nvim_lsp = require("cmp_nvim_lsp")
	local capabilities = cmp_nvim_lsp.default_capabilities()

	local severity = vim.diagnostic.severity
	vim.diagnostic.config({
		signs = {
			text = {
				[severity.ERROR] = diagnostic_signs.Error,
				[severity.WARN] = diagnostic_signs.Warn,
				[severity.HINT] = diagnostic_signs.Hint,
				[severity.INFO] = diagnostic_signs.Info,
			},
		},
	})

	vim.api.nvim_create_autocmd("LspAttach", {
		callback = function(args)
			local bufnr = args.buf
			local client = vim.lsp.get_client_by_id(args.data.client_id)
			on_attach(client, bufnr)
		end,
	})

	vim.lsp.config.lua_ls = {
		capabilities = capabilities,
		settings = {
			Lua = {
				diagnostics = {
					globals = { "vim" },
				},
				workspace = {
					library = {
						vim.fn.expand("$VIMRUNTIME/lua"),
						vim.fn.expand("$XDG_CONFIG_HOME") .. "/nvim/lua",
					},
				},
			},
		},
	}

	vim.lsp.config.jsonls = {
		capabilities = capabilities,
		filetypes = { "json", "jsonc" },
	}

	vim.lsp.config.pyright = {
		capabilities = capabilities,
		settings = {
			pyright = {
				disableOrganizeImports = false,
			},
			python = {
				analysis = {
					useLibraryCodeForTypes = true,
					autoSearchPaths = true,
					diagnosticMode = "workspace",
					autoImportCompletions = true,
				},
			},
		},
	}

	vim.lsp.config.ts_ls = {
		capabilities = capabilities,
		filetypes = {
			"typescript",
			"javascript",
			"typescriptreact",
			"javascriptreact",
		},
		settings = {
			typescript = {
				indentStyle = "space",
				indentSize = 2,
			},
		},
		root_markers = { "package.json", "tsconfig.json", ".git" },
	}

	vim.lsp.config.bashls = {
		capabilities = capabilities,
		filetypes = { "sh", "aliasrc" },
	}

	vim.lsp.config.solidity_ls = {
		capabilities = capabilities,
		filetypes = { "solidity" },
	}

	vim.lsp.config.emmet_ls = {
		capabilities = capabilities,
		filetypes = {
			"typescriptreact",
			"javascriptreact",
			"javascript",
			"css",
			"sass",
			"scss",
			"less",
			"svelte",
			"vue",
			"html",
		},
	}

	vim.lsp.config.dockerls = {
		capabilities = capabilities,
	}

	vim.lsp.config.lemminx = {
		capabilities = capabilities,
		filetypes = { "xml", "xsd", "xsl", "xslt", "svg" },
	}

	vim.lsp.config.powershell_es = {
		capabilities = capabilities,
		filetypes = { "ps1", "psm1", "psd1" },
		settings = {
			powershell = {
				codeFormatting = {
					autoCorrectAliases = true,
					preset = "OTBS",
					openBraceOnSameLine = true,
					newLineAfterOpenBrace = true,
					newLineAfterCloseBrace = true,
					pipelineIndentationStyle = "IncreaseIndentationForFirstPipeline",
					whitespaceBeforeOpenBrace = true,
					whitespaceBeforeOpenParen = true,
					whitespaceAroundOperator = true,
					whitespaceAfterSeparator = true,
					whitespaceBetweenParameters = false,
					whitespaceInsideBrace = true,
					addWhitespaceAroundPipe = true,
				},
				scriptAnalysis = {
					enable = true,
				},
			},
		},
	}

	vim.lsp.config.clangd = {
		capabilities = capabilities,
		cmd = {
			"clangd",
			"--offset-encoding=utf-16",
		},
	}

	vim.lsp.config.intelephense = {
		capabilities = capabilities,
		filetypes = { "php" },
		settings = {
			intelephense = {
				files = {
					maxSize = 1000000,
				},
				format = {
					enable = true,
				},
			},
		},
	}

	local luacheck = require("efmls-configs.linters.luacheck")
	local stylua = require("efmls-configs.formatters.stylua")
	local eslint = require("efmls-configs.linters.eslint")
	local prettier_d = require("efmls-configs.formatters.prettier_d")
	local fixjson = require("efmls-configs.formatters.fixjson")
	local shellcheck = require("efmls-configs.linters.shellcheck")
	local shfmt = require("efmls-configs.formatters.shfmt")
	local hadolint = require("efmls-configs.linters.hadolint")
	local solhint = require("efmls-configs.linters.solhint")
	local rustfmt = require("efmls-configs.formatters.rustfmt")

	vim.lsp.config.efm = {
		filetypes = {
			"lua",
			"json",
			"jsonc",
			"sh",
			"javascript",
			"javascriptreact",
			"typescript",
			"typescriptreact",
			"svelte",
			"vue",
			"markdown",
			"dockerfile",
			"solidity",
			"html",
			"css",
			"rust",
		},
		init_options = {
			documentFormatting = true,
			documentRangeFormatting = true,
			hover = true,
			documentSymbol = true,
			codeAction = true,
			completion = true,
		},
		settings = {
			languages = {
				lua = { luacheck, stylua },
				-- python: the ruff server lints and formats (efm's ruff linter is silent outside a project root)
				typescript = { eslint, prettier_d },
				json = { fixjson },
				jsonc = { fixjson },
				sh = { shellcheck, shfmt },
				javascript = { eslint, prettier_d },
				javascriptreact = { eslint, prettier_d },
				typescriptreact = { eslint, prettier_d },
				svelte = { eslint, prettier_d },
				vue = { eslint, prettier_d },
				markdown = { prettier_d },
				dockerfile = { hadolint },
				solidity = { solhint, prettier_d },
				html = { prettier_d },
				css = { prettier_d },
				rust = { rustfmt },
			},
		},
	}

	vim.lsp.enable({
		"lua_ls",
		"jsonls",
		"pyright",
		"ts_ls",
		"bashls",
		"solidity_ls",
		"emmet_ls",
		"dockerls",
		"lemminx",
		"clangd",
		"intelephense",
		"efm",
	})
end

return {
	"neovim/nvim-lspconfig",
	config = config,
	lazy = false,
	dependencies = {
		{ "windwp/nvim-autopairs", opts = {} },
		"williamboman/mason.nvim",
		"creativenull/efmls-configs-nvim",
		"hrsh7th/nvim-cmp",
		"hrsh7th/cmp-buffer",
		"hrsh7th/cmp-nvim-lsp",
	},
}
