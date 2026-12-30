return {
	"mfussenegger/nvim-dap-python",
	ft = "python",
	config = function()
		local is_win = vim.fn.has("win32") == 1
		local default_py = is_win and "python" or "python3"
		local venv_bin = is_win and "/Scripts/python.exe" or "/bin/python"

		require("dap-python").setup(default_py)

		local dap = require('dap')
		dap.configurations.python = {
			{
				type = 'python',
				request = 'launch',
				name = "Launch file",
				program = "${file}",
				pythonPath = function()
					local cwd = vim.fn.getcwd()
					if vim.fn.executable(cwd .. '/venv' .. venv_bin) == 1 then
						return cwd .. '/venv' .. venv_bin
					elseif vim.fn.executable(cwd .. '/.venv' .. venv_bin) == 1 then
						return cwd .. '/.venv' .. venv_bin
					else
						return default_py
					end
				end,
			},
		}
	end,
	dependencies = {
		"mfussenegger/nvim-dap",
		"rcarriga/nvim-dap-ui",
	},
}
