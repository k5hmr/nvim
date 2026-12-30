-- auto-format on save and on read
local lsp_fmt_group = vim.api.nvim_create_augroup("LspFormattingGroup", {})

local function should_format()
	local filetype = vim.bo.filetype
	-- Never autoformat C/C++ files
	if filetype == "c" or filetype == "cpp" then
		return false
	end
	return true
end

local function has_formatting_client()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	for _, client in ipairs(clients) do
		if client:supports_method("textDocument/formatting") then
			return true
		end
	end
	return false
end

-- Run `ruff check --fix` on the current python buffer's file, then reload.
local function ruff_autofix()
	if vim.bo.filetype ~= "python" then
		return
	end
	if vim.fn.executable("ruff") == 0 then
		return
	end
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" or vim.fn.filereadable(file) == 0 then
		return
	end
	vim.fn.jobstart({ "ruff", "check", "--fix", "--unsafe-fixes", "--quiet", file }, {
		on_exit = function()
			vim.schedule(function()
				if vim.api.nvim_buf_is_valid(0) and vim.api.nvim_buf_get_name(0) == file then
					vim.cmd("checktime")
				end
			end)
		end,
	})
end

-- Format on save
vim.api.nvim_create_autocmd("BufWritePre", {
	group = lsp_fmt_group,
	callback = function()
		if not should_format() then
			return
		end

		-- Try to format with any available LSP that supports formatting
		vim.lsp.buf.format({ async = true })
	end,
})

-- Run ruff autofix after writing python files
vim.api.nvim_create_autocmd("BufWritePost", {
	group = lsp_fmt_group,
	pattern = "*.py",
	callback = ruff_autofix,
})

-- Format on read
vim.api.nvim_create_autocmd("BufReadPost", {
	group = lsp_fmt_group,
	callback = function()
		if not should_format() then
			return
		end

		-- For python, run ruff --fix first to repair indent/syntax issues
		-- before LSP formatting tries (and potentially fails) on the buffer.
		if vim.bo.filetype == "python" then
			ruff_autofix()
		end

		-- Wait for LSP to attach, with retry logic for PowerShell and other slow LSPs
		local max_attempts = 20
		local attempt = 0
		local function try_format()
			attempt = attempt + 1
			if has_formatting_client() then
				vim.lsp.buf.format({ async = false })
			elseif attempt < max_attempts then
				vim.defer_fn(try_format, 200)
			end
		end
		vim.defer_fn(try_format, 200)
	end,
})

-- highlight on yank
local highlight_yank_group = vim.api.nvim_create_augroup("HighlightYankGroup", {})
vim.api.nvim_create_autocmd("TextYankPost", {
	group = highlight_yank_group,
	callback = function()
		vim.highlight.on_yank()
	end,
})


