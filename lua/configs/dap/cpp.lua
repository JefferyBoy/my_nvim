local dap = require("dap")
local mason_root = vim.fn.stdpath("data") .. "/mason"
local mason_bin = mason_root .. "/bin"
local debug_program_bin = ""

-- c, c++, rust
dap.adapters.gdb = {
	type = "executable",
	command = "gdb",
	args = {
		"-i",
		"dap",
	},
}
-- lldb没有dap的交互接口（interpreter），使用codelldb代替
dap.adapters.codelldb = {
	type = "server",
	port = "${port}",
	executable = {
		command = "codelldb",
		args = { "--port", "${port}" },
	},
}

dap.configurations.cpp = {
	{
		name = "Launch(gdb)",
		type = "gdb",
		request = "launch",
		program = function()
			return vim.fn.input("Enter executable path: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		runInTerminal = false,
		-- stopAtBeginningOfMainSubprogram = true,
		args = {},
		options = {
			showDisassembly = "never", -- 不显示汇编代码
		},
	},
	{
		name = "Attach(gdb)",
		type = "gdb",
		request = "attach",
		program = function()
      -- 注意ELF文件需要带调试符号才行
			return vim.fn.input("Enter executable path: ", vim.fn.getcwd() .. "/", "file")
		end,
		pid = function()
			return tonumber(vim.fn.input("Attach pid: "))
		end,
	},
	{
		name = "Launch(codelldb)",
		type = "codelldb",
		request = "launch",
		program = function()
      -- 注意ELF文件需要带调试符号才行
			return vim.fn.input("Enter executable path: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopOnEntry = false,
		runInTerminal = false,
		stopAtBeginningOfMainSubprogram = true,
		args = {},
		options = {
			showDisassembly = "never", -- 不显示汇编代码
		},
	},
	{
		name = "Android Launch",
		type = "codelldb",
		request = "launch",
		program = function()
      -- 注意ELF文件需要带调试符号才行
			debug_program_bin = vim.fn.input("Enter executable path: ", vim.fn.getcwd() .. "/", "file")
			return debug_program_bin
		end,
		host = "localhost",
		port = "5039",
		-- 进入调试session后的工作目录，在远程调试时，这个应该是远程的工作目录
		cwd = "/data/local/tmp/",
		stopOnEntry = false,
		runInTerminal = false,
		args = {},
		initCommands = function()
			-- 初始化 LLDB 命令
			return {
				"platform select remote-android",
				"platform connect connect://localhost:5039",
				"platform settings -w /data/local/tmp/",
			}
		end,
		preRunCommands = function()
			-- adb端口转发
			vim.fn.system("adb forward tcp:5039 tcp:5039", "")
			-- 启动LLDB服务（系统默认没有lldb-server，需要从ndk或者aosp/prebuilts下找到push进去）
			vim.fn.system('adb shell lldb-server platform --server --listen "*:5039" &', "")
			-- 推送调试程序到远程
			vim.fn.system("adb push " .. debug_program_bin .. " /data/local/tmp/", "")
			-- 等待lldb启动
			vim.fn.system("sleep 1")
			return {}
		end,
	},
  -- 调试安卓动态库时，需要push带调试符号的动态库进去替换
	{
		name = "Android Attach",
		type = "codelldb",
		request = "attach",
		host = "localhost",
		port = "5039",
		cwd = "/data/local/tmp/",
		pid = function()
			local android_pid = vim.fn.input("Enter pid: ", "")
			return tonumber(android_pid)
		end,
		initCommands = {
			"platform select remote-android",
			"platform connect connect://localhost:5039",
			"platform settings -w /data/local/tmp/",
		},
		preRunCommands = function()
			-- adb端口转发
			vim.fn.system("adb forward tcp:5039 tcp:5039", "")
			-- 启动LLDB服务（系统默认没有lldb-server，需要从ndk或者aosp/prebuilts下找到push进去）
			vim.fn.system('adb shell lldb-server platform --server --listen "*:5039" &', "")
			-- 等待lldb启动
			vim.fn.system("sleep 1")
			return {}
		end,
	},
}

dap.configurations.c = dap.configurations.cpp
dap.configurations.rust = dap.configurations.cpp
