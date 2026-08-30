-- codecompanion.nvim插件的配置
-- 官方文档：https://codecompanion.olimorris.dev
-- 项目仓库：https://github.com/olimorris/codecompanion.nvim
-- 本地代码：~/.local/share/nvim/lazy/codecompanion.nvim/
local M = {}
local local_adapter = require("configs.ai.codecompanion_local_adapter")

M.lazy_config = {
	"olimorris/codecompanion.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-treesitter/nvim-treesitter",
		-- 聊天界面使用markdown渲染
		{
			"MeanderingProgrammer/render-markdown.nvim",
			ft = { "markdown", "codecompanion" },
		},
		-- 支持mcp
		"ravitemer/mcphub.nvim",
		-- 历史记录
		"ravitemer/codecompanion-history.nvim",
		-- 代码对比，使用 @insert_edit_into_file
		{
			"echasnovski/mini.diff",
			config = function()
				local diff = require("mini.diff")
				diff.setup({
					source = diff.gen_source.none(),
				})
			end,
		},
		-- 粘贴图片到buffer中
		{
			"HakonHarnes/img-clip.nvim",
			opts = {
				filetypes = {
					codecompanion = {
						prompt_for_file_name = false,
						template = "[Image]($FILE_PATH)",
						use_absolute_path = true,
					},
				},
			},
		},
	},
	config = function()
		-- 系统提示词可以看codecompanion仓库init.lua中SYSTEM_PROMPT
		require("codecompanion").setup({
			opts = {
				log_level = "ERROR", -- TRACE|DEBUG|ERROR|INFO
				send_code = true,
				language = "Chinese",
			},
			interactions = {
				-- 聊天助手
				chat = {
					adapter = {
						name = "local_adapter",
						model = local_adapter.get_current_model(),
					},
				},
				-- CodeCompanionCli配置，通过内置终端执行其它的ai工具
				cli = {
					agent = "opencode",
					agents = {
						claude_code = {
							cmd = "claude",
							args = {},
							description = "Claude Code CLI",
						},
						opencode = {
							cmd = "opencode",
							args = {},
							description = "Opencode cli",
							provider = "terminal",
						},
					},
				},
				inline = {
					adapter = {
						name = "local_adapter",
						model = local_adapter.get_current_model(),
					},
				},
			},
			display = {
				inline = {
					-- vertical|horizontal|buffer
					layout = "vertical",
				},
				diff = {
					enabled = false,
				},
				cli = {
					window = {
						layout = "vertical",
						width = 0.4,
						height = 0.6,
						opts = {
							list = false,
						},
					},
				},
			},
			adapters = {
				http = {
					-- 融合各大模型API
					local_adapter = function()
						return require("codecompanion.adapters").extend("openai", {
							name = "local_adatper",
							formatted_name = "local_adapter",
							env = {
								api_key = vim.env.OMNIROUTE_API_KEY,
							},
							url = "http://127.0.0.1:20128/v1/chat/completions",
							schema = {
								model = {
									default = local_adapter.get_current_model,
									choices = local_adapter.get_models(),
								},
							},
						})
					end,
				},
				acp = {
					claude_code = function()
						return require("codecompanion.adapters").extend("claude_code", {
							defaults = {
								mcpServers = "inherit_from_config",
							},
						})
					end,
				},
				prompt_library = {
					-- 添加翻译文本的功能
					["translate"] = {
						interaction = "chat",
						description = "Translate to chinese",
						prompts = {
							{
								role = "user",
								content = function(context)
									local code = require("codecompanion.helpers.actions").get_code(
										context.start_line,
										context.end_line
									)
									prompt = [[
You are a language translation assistant. 
1. If the user's input is in Chinese, output in English.
2. If the user's input is not in Chinese, output in Chinese.

The translate content: 
%s
]]
									return string.format(prompt, code)
								end,
							},
						},
						opts = {
							alias = "translate",
							auto_submit = true,
							placement = "new",
						},
					},
				},
				extensions = {
					mcphub = {
						callback = "mcphub.extensions.codecompanion",
						opts = {
							make_vars = true,
							make_slash_commands = true,
							show_result_in_chat = true,
						},
					},
					history = {
						enabled = true,
						opts = {
							-- 打开历史记录buffer
							keymap = "gh",
							save_chat_keymap = "sc",
							auto_save = true,
							picker = "telescope",
							expiration_days = 0,
							dir_to_save = vim.fn.stdpath("data") .. "/codecompanion-history",
						},
					},
				},
			},
		})
	end,
}

return M
