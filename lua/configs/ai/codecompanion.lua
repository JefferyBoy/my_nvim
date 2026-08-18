local M = {}
local oneapi = require("configs.ai.oneapi")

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
			strategies = {
				chat = {
					adapter = "oneapi",
					roles = {
						llm = function(adapter)
							local model = ""
							if type(adapter.schema.model.default) == "function" then
								model = adapter.schema.model.default()
							else
								model = adapter.schema.model.default
							end
							return "雷总 (" .. model .. ")"
						end,
						-- user = os.getenv("USER"),
						user = "小雷",
					},
				},
				inline = {
					adapter = "oneapi",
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
			},
			adapters = {
				-- OpenCode ACP 配置
				opencode = function()
					return require("codecompanion.adapters").acp({
						url = "http://127.0.0.1:4096",
						timeout = 10000,
					})
				end,
				http = {
					-- 本地部署的ollama
					ollama_local = function()
						return require("codecompanion.adapters").extend("openai", {
							name = "ollama_local",
							url = "http://127.0.0.1:11434/v1/chat/completions",
							schema = {
								model = {
									default = function()
										return "qwen3.5:9b"
									end,
									choices = {
										"qwen3:8b",
										"qwen3.5:2b",
										"qwen3.5:9b",
										"deepseek-coder:6.7b",
										"deepseek-r1:1.5b",
									},
								},
							},
						})
					end,
					-- 融合各大模型API
					oneapi = function()
						return require("codecompanion.adapters").extend("openai", {
							name = "oneapi",
							formatted_name = "oneapi",
							env = {
								api_key = vim.env.ONE_API_KEY,
							},
							url = "http://127.0.0.1:20128/v1/chat/completions",
							schema = {
								model = {
									default = oneapi.get_current_model,
									choices = oneapi.get_models(),
								},
							},
						})
					end,
					deepseek = function()
						return require("codecompanion.adapters").extend("deepseek", {
							env = {
								api_key = vim.env.DEEPSEEK_API_KEY,
							},
						})
					end,
					siliconflow = function()
						return require("codecompanion.adapters").extend("openai", {
							name = "siliconflow",
							formatted_name = "siliconflow",
							env = {
								api_key = vim.env.SILICONFLOW_API_KEY,
							},
							url = "https://api.siliconflow.cn/v1/chat/completions",
							schema = {
								model = {
									default = function()
										return ""
									end,
									choices = {},
								},
							},
						})
					end,
					aliyun_bailian = function()
						return require("codecompanion.adapters").extend("openai", {
							name = "aliyun_bailian",
							formatted_name = "aliyun_bailian",
							env = {
								api_key = vim.env.ALIYUN_BAILIAN_API_KEY,
							},
							url = "https://dashscope.aliyuncs.com/compatible-mode/v1/chat/completions",
							schema = {
								model = {
									default = function()
										return ""
									end,
									choices = {},
								},
							},
						})
					end,
				},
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
				-- 在命令行中读取API_kEY的配置方式，更安全
				acp = {},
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
		})
	end,
}

return M
