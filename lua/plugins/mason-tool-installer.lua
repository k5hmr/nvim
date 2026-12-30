return {
	"WhoIsSethDaniel/mason-tool-installer.nvim",
	dependencies = { "williamboman/mason.nvim" },
	event = "VeryLazy",
	opts = function()
		local tools = {
			"ast-grep",
			"bash-language-server",
			"biome",
			"clang-format",
			"clangd",
			"cpplint",
			"debugpy",
			"dockerfile-language-server",
			"efm",
			"emmet-ls",
			"eslint-lsp",
			"eslint_d",
			"fixjson",
			"hadolint",
			"intelephense",
			"json-lsp",
			"lemminx",
			"lua-language-server",
			"powershell-editor-services",
			"prettier",
			"prettierd",
			"pyright",
			"ruff",
			-- "rustfmt": no longer in the mason registry, install it with `rustup component add rustfmt`
			"shellcheck",
			"shfmt",
			"solhint",
			"solidity-ls",
			"stylua",
			"tailwindcss-language-server",
			"typescript-language-server",
			"vscode-solidity-server",
		}
		-- luacheck is built through luarocks; only request it where luarocks exists
		if vim.fn.executable("luarocks") == 1 then
			table.insert(tools, "luacheck")
		end
		return {
			ensure_installed = tools,
			auto_update = true,
			run_on_start = true,
		}
	end,
}
