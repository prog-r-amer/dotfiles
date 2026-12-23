do
local dap = require("dap")

dap.adapters.gdb = {
	id = "gdb",
	type = "executable",
	command = "gdb",
	args = { "--quiet", "--interpreter=dap" },
}

dap.adapters["pwa-node"] = {
	type = "server",
	host = "localhost",
	port = "${port}",
	executable = {
		command = js_debug,
		args = { "${port}" },
	},
}
---@diagnostic disable-next-line: inject-field
dap.configurations.c = {
	{
		name = "Run executable (GDB)",
		type = "gdb",
		request = "launch",
		program = function()
			local path = vim.fn.input({
				prompt = "Path to executable: ",
				default = vim.fn.getcwd() .. "/",
				completion = "file",
			})
			return (path and path ~= "") and path or dap.ABORT
		end,
	},
	{
		name = "Run executable with arguments (GDB)",
		type = "gdb",
		request = "launch",
		program = function()
			local path = vim.fn.input({
				prompt = "Path to executable: ",
				default = vim.fn.getcwd() .. "/",
				completion = "file",
			})
			return (path and path ~= "") and path or dap.ABORT
		end,
		args = function()
			local args_str = vim.fn.input({
				prompt = "Arguments: ",
			})
			return vim.split(args_str, " +")
		end,
	},
	{
		name = "Attach to process (GDB)",
		type = "gdb",
		request = "attach",
		processId = require("dap.utils").pick_process,
	},
}
local js_configs = {
	{
		type = "pwa-node",
		request = "attach",
		name = "Attach to Node (port 9229)",
		address = "localhost",
		port = 9229,
		cwd = "${workspaceFolder}",
		sourceMaps = true,
		restart = true, -- reattach when nodemon/--watch restarts the server
		skipFiles = { "<node_internals>/**", "**/node_modules/**" },
	},
	{
		type = "pwa-node",
		request = "attach",
		name = "Attach to process (pick PID)",
		processId = require("dap.utils").pick_process,
		cwd = "${workspaceFolder}",
	},
}
---@diagnostic disable-next-line: inject-field
dap.configurations.javascript = js_configs
---@diagnostic disable-next-line: inject-field
dap.configurations.typescript = js_configs
end
