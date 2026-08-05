local M = {}
local user_home = os.getenv("HOME")
local cwd_str = string.gsub(vim.fn.getcwd(), "/", "_")

local jdtls_workspace_dir = user_home .. "/.cache/jdtls/workspace/" .. cwd_str
local nvim_config_dir = vim.fn.stdpath("config")

local jdk_home = "/usr/lib/jvm/java-21-openjdk"

-- jdtls新版本必须要jdk21及以上
M.config_eclipse = {
	cmd = {
		"jdtls",
		"--java-executable", jdk_home .. "/bin/java",
		"-xms1g",
		"-xmx4g",
		-- 禁用gradle、maven、tycho项目检测
		"-dtycho.enabled=false",
		"-dgradle.enabled=false",
		"-dmaven.enabled=false",
		"--configuration",
		jdtls_workspace_dir .. "/config",
		"-data",
		jdtls_workspace_dir,
	},
	-- root_dir = vim.fs.dirname(vim.fs.find({ "gradlew", "mvnw" }, { upward = true })[1]),
	-- root_dir = path:new(vim.fn.getcwd() .. '/gradlew'):exists() and vim.fn.getcwd() or "",
	root_dir = vim.fn.getcwd(),
	init_options = {
		bundles = {
			-- java调试adapter https://github.com/microsoft/java-debug
			vim.fn.glob(nvim_config_dir .. "/data/com.microsoft.java.debug.plugin-*.jar", true),
		},
	},
	settings = {
		java = {
			-- 不自动导入 maven/gradle 项目
			-- 用 eclipse 格式
			import = {
				maven = { enabled = false },
				gradle = { enabled = false },
				eclipse = { enabled = true },
			},
			configuration = {
				-- 设置编译输出目录
				outputpath = "bin_jdtls",
				-- 禁用构建配置更新
				updatebuildconfiguration = "disabled",
			},
			autobuild = {
				-- 禁用自动构建
				enabled = false,
			},
			indexer = {
				-- 设置索引线程数
				numberofprocessors = 16,
			},
		},
	},

}

M.config = {
	cmd = {
		"jdtls",
		"--java-executable", jdk_home .. "/bin/java",
		"-xms1g",
		"-xmx4g",
		-- 禁用gradle、maven、tycho项目检测
		"-dtycho.enabled=false",
		"-dgradle.enabled=true",
		"-dmaven.enabled=true",
		"--configuration",
		jdtls_workspace_dir .. "/config",
		"-data",
		jdtls_workspace_dir,
	},
	-- root_dir = vim.fs.dirname(vim.fs.find({ "gradlew", "mvnw" }, { upward = true })[1]),
	-- root_dir = path:new(vim.fn.getcwd() .. '/gradlew'):exists() and vim.fn.getcwd() or "",
	root_dir = vim.fn.getcwd(),
	init_options = {
		bundles = {
			-- java调试adapter https://github.com/microsoft/java-debug
			vim.fn.glob(nvim_config_dir .. "/data/com.microsoft.java.debug.plugin-*.jar", true),
		},
	},
	settings = {
		java = {
			-- 不自动导入 maven/gradle 项目
			-- 用 eclipse 格式
			import = {
				maven = { enabled = true },
				gradle = { enabled = true },
				eclipse = { enabled = true },
			},
			configuration = {
				-- 设置编译输出目录
				outputpath = "bin_jdtls",
				-- 禁用构建配置更新
				updatebuildconfiguration = "disabled",
			},
			autobuild = {
				-- 禁用自动构建
				enabled = false,
			},
			indexer = {
				-- 设置索引线程数
				numberofprocessors = 16,
			},
		},
	},
}

-- 在这里配置jdtls无法进行调试java程序，改用ftplugin/java.lua中配置
-- vim.lsp.config("jdtls", config)
-- vim.lsp.enable("jdtls")

return M
