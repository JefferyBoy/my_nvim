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
		-- JVM参数必须用 --jvm-arg= 传（否则被 jdtls.py 丢弃，堆一直用默认值）
		"--jvm-arg=-Xms4g",
		"--jvm-arg=-Xmx16g",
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
				-- 排除大型构建/生成目录，减少索引总量（AOSP的out/等）
				exclusions = {
					"**/out/**",
					"**/build/**",
					"**/node_modules/**",
					"**/.gradle/**",
					"**/.repo/**",
					"**/.metadata/**",
				},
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
		},
	},

}

M.config = {
	cmd = {
		"jdtls",
		"--java-executable", jdk_home .. "/bin/java",
		-- JVM参数必须用 --jvm-arg= 传（否则被 jdtls.py 丢弃，堆一直用默认值）
		"--jvm-arg=-Xms4g",
		"--jvm-arg=-Xmx16g",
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
				-- 排除大型构建/生成目录，减少索引总量
				exclusions = {
					"**/out/**",
					"**/build/**",
					"**/node_modules/**",
					"**/.gradle/**",
					"**/.repo/**",
					"**/.metadata/**",
				},
				-- gradle 并行构建，加快 import 阶段
				gradle = {
					enabled = true,
					arguments = { "--parallel" },
				},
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
			-- maven/gradle import 阶段并行构建（JDT核心索引仍是单线程）
			maxConcurrentBuilds = 4,
		},
	},
}

-- 在这里配置jdtls无法进行调试java程序，改用ftplugin/java.lua中配置
-- vim.lsp.config("jdtls", config)
-- vim.lsp.enable("jdtls")

return M
