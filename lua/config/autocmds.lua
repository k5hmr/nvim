-- auto-format on save
local lsp_fmt_group = vim.api.nvim_create_augroup("LspFormattingGroup", {})

local function should_format()
	local filetype = vim.bo.filetype
	-- Never autoformat C/C++ files
	if filetype == "c" or filetype == "cpp" then
		return false
	end
	return true
end

-- lua_ls and ts_ls can format too, but stylua and prettier (through efm) own those files
local function is_formatter(client)
	return client.name ~= "lua_ls"
		and client.name ~= "ts_ls"
		and client:supports_method("textDocument/formatting")
end

local function has_formatting_client()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	for _, client in ipairs(clients) do
		if is_formatter(client) then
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
	vim.fn.jobstart({ "ruff", "check", "--fix", "--quiet", file }, {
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
		-- sync, so the formatted text is what gets written
		if should_format() and has_formatting_client() then
			vim.lsp.buf.format({ async = false, filter = is_formatter })
		end
	end,
})

-- Run ruff autofix after writing python files
vim.api.nvim_create_autocmd("BufWritePost", {
	group = lsp_fmt_group,
	pattern = "*.py",
	callback = ruff_autofix,
})
