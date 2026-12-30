-- New installs get nvim-treesitter's `main` branch (the rewrite; the old
-- `nvim-treesitter.configs` module no longer exists). Highlighting/folding are
-- native Neovim features, this plugin only installs parsers and provides indentexpr.
-- Installs that still have the frozen `master` branch keep its module setup.

local ensure_installed = {
	"bash", "c", "c_sharp", "cmake", "cpp", "css", "diff", "dockerfile", "dot",
	"git_config", "git_rebase", "gitattributes", "gitcommit", "gitignore", "gpg",
	"html", "http", "java", "javascript", "jq", "jsdoc", "json", "json5", "jsonnet",
	"kotlin", "lua", "luadoc", "make", "matlab", "meson", "nasm", "objdump",
	"pascal", "passwd", "perl", "php", "phpdoc", "powershell", "printf", "python",
	"regex", "ruby", "rust", "scss", "smali", "sql", "ssh_config", "strace",
	"typescript", "tsx", "typoscript", "vim", "vimdoc", "vue", "xcompose", "xml",
	"yaml",
}

-- Incremental selection (the old `incremental_selection` module):
-- <C-s> in normal mode starts at the node under the cursor,
-- <C-s> in visual mode grows to the parent node, <BS> shrinks back.
local sel_stack = {}

local function select_node(node)
	local sr, sc, er, ec = node:range()
	if ec == 0 and er > sr then
		er = er - 1
		ec = #vim.fn.getline(er + 1)
	end
	vim.cmd("normal! \27")
	vim.fn.setpos("'<", { 0, sr + 1, sc + 1, 0 })
	vim.fn.setpos("'>", { 0, er + 1, math.max(ec, 1), 0 })
	vim.cmd("normal! gv")
end

local function same_range(a, b)
	local a1, a2, a3, a4 = a:range()
	local b1, b2, b3, b4 = b:range()
	return a1 == b1 and a2 == b2 and a3 == b3 and a4 == b4
end

local function init_selection()
	local ok, node = pcall(vim.treesitter.get_node)
	if not ok or not node then
		return
	end
	sel_stack = { node }
	select_node(node)
end

local function node_incremental()
	local top = sel_stack[#sel_stack]
	if not top then
		return init_selection()
	end
	local parent = top:parent()
	while parent and same_range(parent, top) do
		parent = parent:parent()
	end
	if parent then
		table.insert(sel_stack, parent)
		select_node(parent)
	else
		select_node(top)
	end
end

local function node_decremental()
	if #sel_stack > 1 then
		table.remove(sel_stack)
	end
	if sel_stack[#sel_stack] then
		select_node(sel_stack[#sel_stack])
	end
end

local config = function()
	-- `master` branch still installed: set it up the old way, nothing below applies.
	local on_master, configs = pcall(require, "nvim-treesitter.configs")
	if on_master then
		configs.setup({
			indent = {
				enable = true,
			},
			ensure_installed = ensure_installed,
			auto_install = true,
			highlight = {
				enable = true,
				additional_vim_regex_highlighting = true,
			},
			incremental_selection = {
				enable = true,
				keymaps = {
					init_selection = "<C-s>",
					node_incremental = "<C-s>",
					scope_incremental = false,
					node_decremental = "<BS>",
				},
			},
		})
		return
	end

	-- Windows: no MSVC here, so compile parsers with zig via the zigcc wrapper
	-- (~/.local/bin/zigcc.exe rewrites the msvc --target that tree-sitter passes).
	if vim.fn.has("win32") == 1 and not vim.env.CC then
		local zigcc = vim.fn.expand("~/.local/bin/zigcc.exe")
		if vim.fn.executable(zigcc) == 1 then
			vim.env.CC = zigcc
		end
	end

	local ts = require("nvim-treesitter")
	ts.setup({})

	-- Only ask for parsers that this nvim-treesitter version knows about.
	local available = {}
	for _, lang in ipairs(ts.get_available()) do
		available[lang] = true
	end
	local wanted = vim.tbl_filter(function(lang)
		return available[lang]
	end, ensure_installed)

	local installed = {}
	for _, lang in ipairs(ts.get_installed()) do
		installed[lang] = true
	end
	local missing = vim.tbl_filter(function(lang)
		return not installed[lang]
	end, wanted)
	if #missing > 0 then
		ts.install(missing)
	end

	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("TreesitterSetup", {}),
		callback = function(args)
			local buf = args.buf
			local lang = vim.treesitter.language.get_lang(args.match) or args.match

			-- auto_install = true
			if available[lang] and not installed[lang] then
				installed[lang] = true
				ts.install({ lang })
			end

			-- highlight = { enable = true, additional_vim_regex_highlighting = true }
			if pcall(vim.treesitter.start, buf, lang) then
				vim.bo[buf].syntax = "ON"
				-- indent = { enable = true }
				vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
			end
		end,
	})

	vim.keymap.set("n", "<C-s>", init_selection, { desc = "Treesitter: start selection" })
	vim.keymap.set("x", "<C-s>", node_incremental, { desc = "Treesitter: grow selection" })
	vim.keymap.set("x", "<BS>", node_decremental, { desc = "Treesitter: shrink selection" })
end

return {
	"nvim-treesitter/nvim-treesitter",
	-- no `branch`: a new install follows the default (`main`), an old one stays on `master`
	build = ":TSUpdate",
	lazy = false,
	config = config,
}
