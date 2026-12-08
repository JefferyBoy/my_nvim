-- lazy.nvim包管理
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)
local fileutil = require("utils.file")

-- 插件列表
local plugins = {
	-- 输入快捷键时显示提示
	{
		"folke/which-key.nvim",
		event = "VeryLazy",
	},
	{
		"folke/neoconf.nvim",
		cmd = "Neoconf",
	},
	"folke/neodev.nvim",
	-- telescope显示各种窗口
	{
		"nvim-telescope/telescope.nvim",
		-- tag = "v0.2.2",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"jonarrien/telescope-cmdline.nvim",
		},
		config = function(_, opts)
			require("configs/telescope").setup()
		end,
	},
	-- UI组件
	"MunifTanjim/nui.nvim",
	-- 代码高亮
	{
		"nvim-treesitter/nvim-treesitter",
		config = function()
			require("configs/treesitter")
		end,
	},
	-- 在编辑器顶部常驻显示当前函数的名称，类似Idea的Sticky-lines
	{
		"nvim-treesitter/nvim-treesitter-context",
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("treesitter-context").setup()
		end,
	},
	-- 文件侧边栏
	{
		"nvim-tree/nvim-tree.lua",
		config = function()
			require("configs/nvimtree")
		end,
	},
	-- 快捷注释
	{
		"numToStr/Comment.nvim",
		opts = {},
		lazy = false,
	},
	-- lazygit
	{
		"kdheepak/lazygit.nvim",
		cmd = {
			"LazyGit",
			"LazyGitConfig",
			"LazyGitCurrentFile",
			"LazyGitFilter",
			"LazyGitFilterCurrentFile",
		},
		-- optional for floating window border decoration
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
	},
	-- lsp
	{
		"williamboman/mason.nvim",
		config = function()
			require("configs/mason")
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			require("configs/lspconfig")
		end,
	},
	-- 颜色串显示，打开大文件会导致很慢，大文件时不要加载这个插件
	{
		"norcalli/nvim-colorizer.lua",
		support_large_file = false,
		config = function()
			require("colorizer").setup(nil, {
				RGB = true,
				RRGGBB = true,
				names = true,
				RRGGBBAA = false,
				rgb_fn = true,
				hsl_fn = true,
				css = true,
				css_fn = true,
				mode = "background",
			})
		end,
	},
	-- 主题theme
	{
		"catppuccin/nvim",
		name = "catppuccin",
		config = function()
			require("configs/catppuccin")
		end,
	},
	-- 状态栏
	{
		"romgrk/barbar.nvim",
		dependencies = {
			"lewis6991/gitsigns.nvim",
			"nvim-tree/nvim-web-devicons",
		},
		init = function()
			vim.g.barbar_auto_setup = false
		end,
		opts = {
			animation = true,
			insert_at_start = true,
		},
		version = "^1.7.0",
	},
	-- 终端
	{
		"akinsho/toggleterm.nvim",
		version = "*",
		config = function()
			require("toggleterm").setup({
				shell = "zsh",
			})
		end,
	},
	-- 括号引号等成对符号处理
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		config = true,
	},
	-- ts中写html标签自动闭合
	{
		"windwp/nvim-ts-autotag",
	},
	-- 代码提示
	{
		"rafamadriz/friendly-snippets",
		event = "InsertEnter",
		module = { "cmp", "cmp_nvim_lsp" },
	},
	{
		"hrsh7th/nvim-cmp",
		dependencies = "friendly-snippets",
		config = function()
			require("configs/cmp")
		end,
	},
	{
		"L3MON4D3/LuaSnip",
		dependencies = { "rafamadriz/friendly-snippets", "nvim-cmp" },
		build = "make install_jsregexp",
		config = function(_, opts)
			if opts then
				require("luasnip").config.setup(opts)
			end
			require("configs/luasnip")
		end,
	},
	{
		"saadparwaiz1/cmp_luasnip",
		dependencies = "LuaSnip",
	},
	{
		"hrsh7th/cmp-nvim-lua",
		dependencies = "cmp_luasnip",
	},
	{
		"hrsh7th/cmp-nvim-lsp",
		dependencies = "cmp-nvim-lua",
	},
	{
		"hrsh7th/cmp-buffer",
		dependencies = "cmp-nvim-lsp",
	},
	{
		"hrsh7th/cmp-path",
		dependencies = "cmp-buffer",
	},
	-- 生成函数注释
	{
		"danymat/neogen",
		config = function()
			require("neogen").setup({
				enabled = true,
				input_after_comment = true,
				snippet_engine = "luasnip",
			})
		end,
	},
	-- 变量重命名
	{
		"smjonas/inc-rename.nvim",
		config = function()
			require("inc_rename").setup()
		end,
	},
	-- 代码格式化
	{
		"mhartington/formatter.nvim",
		config = function()
			require("configs.formatter")
		end,
	},
	-- 缩进显示、对齐
	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		config = function()
			require("configs.indent_blankline")
		end,
	},
	-- 快速修改成对符号（如引号、括号等）
	{
		"kylechui/nvim-surround",
		version = "main",
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup()
		end,
	},
	-- 底部状态栏
	{
		"nvim-lualine/lualine.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			require("lualine").setup({
				options = {
					theme = "onedark",
				},
				sections = {
					lualine_c = {
						{
							"filename",
							path = 1, -- 0 = 仅文件名, 1 = 相对路径, 2 = 绝对路径, 3 = 仅目录名
							file_status = true, -- 显示文件状态（只读、修改等）
							symbols = {
								modified = "[+]", -- 文件被修改时的符号
								readonly = "[-]", -- 文件只读时的符号
								unnamed = "[NoName]", -- 未命名文件的符号
							},
						},
					},
				},
			})
		end,
	},
	-- 调试
	{
		"mfussenegger/nvim-dap", -- dap协议实现
		dependencies = {
			"rcarriga/nvim-dap-ui", -- 调试UI，函数调用栈、局部变量、监控等
			"nvim-neotest/nvim-nio",
			"theHamsta/nvim-dap-virtual-text", -- 右侧显示灰度变量值的虚拟文字
			"nvim-telescope/telescope-dap.nvim", -- telescope插件，方便查找dap的相关命令
			"jay-babu/mason-nvim-dap.nvim", -- 用于安装各语言调试器
		},
		config = function()
			require("configs.dap")
		end,
	},
	-- todo显示、查找
	{
		"folke/todo-comments.nvim",
		dependencies = { "nvim-lua/plenary.nvim" },
		event = "VeryLazy",
		config = function()
			require("todo-comments").setup()
		end,
	},
	-- 消息提示
	{
		"rcarriga/nvim-notify",
		config = function()
			-- 设置vim.notify为nvim-notify来作为通知处理器
			vim.notify = require("notify")
			require("notify").setup({
				-- 位置可以是 "top_right", "top_left", "bottom_right", "bottom_left" 等
				stages = "fade_in_slide_out",
				-- 3秒后自动消失
				timeout = 3000,
			})
		end,
	},
	-- 翻译
	{
		"voldikss/vim-translator",
		config = function()
			vim.g.translator_target_lang = "zh"
			vim.g.translator_source_lang = "auto"
			vim.g.translator_proxy_url = ""
			-- 'bing', 'google', 'haici', 'iciba'(expired), 'sdcv', 'trans', 'youdao'
			vim.g.translator_default_engines = { "bing", "haici" }
		end,
	},
	-- 代码大纲outline
	{
		"stevearc/aerial.nvim",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
			"nvim-tree/nvim-web-devicons",
		},
		config = function()
			require("aerial").setup({
				-- keymaps = {
				-- 	["<CR>"] = false,
				-- },
			})
		end,
	},
	-- 任务管理
	{
		"stevearc/overseer.nvim",
		config = function()
			require("overseer").setup({
				templates = require("overseer.template.tasks"),
				-- 移除 on_complete_dispose，让任务在 nvim 运行期间保留不被自动清除
				component_aliases = {
					default = {
						"on_exit_set_status",
						"on_complete_notify",
					},
					default_vscode = {
						"default",
						"on_result_diagnostics",
					},
					default_builtin = {
						"on_exit_set_status",
						{ "unique", soft = true },
					},
				},
			})
			-- 添加一个再次执行上一次任务的命令
			vim.api.nvim_create_user_command("OverseerRestartLast", function()
				local overseer = require("overseer")
				local tasks = overseer.list_tasks({ recent_first = true })
				if vim.tbl_isempty(tasks) then
					vim.notify("No tasks found", vim.log.levels.WARN)
				else
					overseer.run_action(tasks[1], "restart")
				end
			end, {})
		end,
	},
	-- nvim-jdtls
	"mfussenegger/nvim-jdtls",
	-- 光标跳转
	{
		"folke/flash.nvim",
		event = "VeryLazy",
		config = function()
			require("flash").setup({
				modes = {
					char = {
						enabled = false,
					},
				},
			})
		end,
		opts = {},
	},
	-- markdown图片显示
	{
		"3rd/image.nvim",
		build = false,
		opts = {
			-- kitty ueberzug sixel
			backend = "kitty",
			processor = "magick_cli",
		},
	},
	--
	-- markdown预览
	{
		"iamcco/markdown-preview.nvim",
		cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
		build = "cd app && npm install",
		init = function()
			vim.g.mkdp_filetypes = { "markdown" }
		end,
		ft = { "markdown" },
	},
	-- 粘贴图片 :PasteImage
	-- {
	-- 	"HakonHarnes/img-clip.nvim",
	-- 	opts = {
	-- 		filetypes = {
	-- 			codecompanion = {
	-- 				prompt_for_file_name = false,
	-- 				template = "[Image]($FILE_PATH)",
	-- 				use_absolute_path = true,
	-- 			},
	-- 		},
	-- 	},
	-- },
	-- 支持显示meriad流程图
	-- {
	-- 	"3rd/diagram.nvim",
	-- 	dependencies = {
	-- 		{ "3rd/image.nvim", opts = {} },
	-- 	},
	-- 	config = function()
	-- 		require("configs.diagram")
	-- 	end,
	-- },
	-- 启动页
	-- {
	-- 	"nvimdev/dashboard-nvim",
	-- 	event = "VimEnter",
	-- 	config = function()
	-- 		require("dashboard").setup({
	-- 			theme = "hyper",
	-- 		})
	-- 	end,
	-- 	dependencies = { { "nvim-tree/nvim-web-devicons" } },
	-- },
	-- 启动页
	{
		"goolord/alpha-nvim",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
			"nvim-lua/plenary.nvim",
		},
		config = function()
			require("alpha").setup(require("alpha.themes.startify").config)
		end,
	},
	-- 侧边滚动条scrollbar
	{
		"petertriho/nvim-scrollbar",
		config = function()
			require("scrollbar").setup({
				show = true,
				show_in_active_only = false,
				set_hightlights = true,
				folds = 1000,
				max_lines = false,
				hide_if_all_visible = false,
				throttle_ms = 100,
				handle = {
					text = " ",
					blend = 30,
					color = "#636e72",
					color_nr = nil,
					highlight = "CursorColumn",
					hide_if_all_visible = true,
				},
			})
		end,
	},
	-- 解析带注释的json
	{
		"Joakker/lua-json5",
		build = "./install.sh",
	},
	-- 支持mcp
	-- {
	-- 	"ravitemer/mcphub.nvim",
	-- 	dependencies = {
	-- 		"nvim-lua/plenary.nvim",
	-- 		"nvim-telescope/telescope.nvim",
	-- 	},
	-- 	build = "npm install -g mcp-hub@latest",
	-- 	config = function()
	-- 		require("configs.mcphub")
	-- 	end,
	-- },
	require("configs.obsidian"),
	-- 书签管理
	{
		"JefferyBoy/bookmark_nvim",
		dir = "/home/mxlei/data/code/vim-bookmark_nvim",
		dependencies = {
			"MunifTanjim/nui.nvim",
		},
		config = function()
			require("bookmark_nvim").setup({
				sidebar = {
					fix_keymap_conflict = true,
					keymaps = {
						bookmark_move_up = "K",
						bookmark_move_down = "J",
					},
				},
			})
		end,
	},
	-- 变量重命名
	"JefferyBoy/renamer.nvim",
	-- terminal模式切换buffer后保持上次的模式
	"JefferyBoy/stay_mode.nvim",
	-- git diff工具
	"JefferyBoy/git_diff.nvim",
	-- 自动切换输入法
	"JefferyBoy/fcitx.nvim",
	-- 关键词快速搜索
	"JefferyBoy/keyword_search.nvim",
	-- 搜索关键词高亮
	{
		"JefferyBoy/search_highlight.nvim",
	},
	-- adb dumpsys分析
	"JefferyBoy/adb_dumpsys.nvim",
	-- {
	-- 	"JefferyBoy/nvterm",
	-- 	dependencies = "akinsho/toggleterm.nvim",
	-- 	config = function()
	-- 		require("toggleterm").setup({
	-- 			command = "zsh",
	-- 		})
	-- 	end,
	-- },
	-- 项目快速查找、切换
	{
		"JefferyBoy/project-list.nvim",
		dependencies = { "nvim-telescope/telescope.nvim" },
		config = function()
			require("project-list").setup()
		end,
	},
	-- 侧边栏显示断点和marks
	{
		"JefferyBoy/sidemark.nvim",
		dependencies = { "mfussenegger/nvim-dap" },
		config = function()
			require("sidemark").setup({
				default_side = "left",
				width = 40,
			})
		end,
	},
	-- FittenCode补全（含敏感内容过滤）
	-- require("configs.ai.fittencode"),
	-- Copilot 补全（含敏感内容过滤）
	-- require("configs.ai.copilot"),
	-- require("configs.ai.cmp-ai").config,
	-- 支持openai、ollama、deepseek、qwen等各模型，功能强大、可定制化
	require("configs.ai.codecompanion").lazy_config,
	-- require("configs.ai.codeium"),
	-- require("configs.ai.avante"),
	--
}

-- 当打开大文件时，移除一些插件，避免打开文件缓慢
if fileutil.current_file_size_mb() > 50 then
	-- 从后往前遍历，避免索引错乱
	for i = #plugins, 1, -1 do
		local plugin = plugins[i]

		-- 判断是否应该删除
		local should_remove = false

		if type(plugin) == "string" then
			-- 字符串形式的插件，没有 support_large_file 字段，应该删除
			should_remove = false
		elseif type(plugin) == "table" then
			-- 表形式的插件，检查 support_large_file 字段
			if plugin.support_large_file == false then
				should_remove = true
			end
		end

		if should_remove then
			table.remove(plugins, i)
		end
	end
end

-- neovide中不支持image.nvim渲染图片，要删除这个插件
-- if vim.g.neovide then
-- 	for i, plugin in ipairs(plugins) do
-- 		if type(plugin) == "string" and plugin == "3rd/image.nvim" then
-- 			table.remove(plugins, i)
-- 			break
-- 		end
-- 		if type(plugin) == "table" and plugin[1] == "3rd/image.nvim" then
-- 			table.remove(plugins, i)
-- 			break
-- 		end
-- 	end
-- end

require("lazy").setup(plugins)
