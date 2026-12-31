return {
	"glepnir/lspsaga.nvim",
	-- lazy = false,
    event = "LspAttach",
	config = function()
		require("lspsaga").setup({})
	end,
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
	},
}
