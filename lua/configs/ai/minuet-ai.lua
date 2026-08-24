local M = {}

-- one-api 网关的 FIM 配置（DeepSeek 风格，走 /v1/completions 文本补全端点，不是 chat 端点）
local FIM_ENDPOINT = "http://localhost:20128/v1/completions"
local FIM_MODEL = "ecarx/ecarx/deepseek-v4-flash"

local function fim_api_key()
	return vim.env.ONE_API_KEY or ""
end

-- 用 one-api 网关的 FIM 接口配置 minuet
local function setup_fim()
	require("minuet").setup({
		provider = "openai_fim_compatible",
		provider_options = {
			openai_fim_compatible = {
				api_key = fim_api_key, -- 传函数读环境变量，避免密钥硬编码
				name = "oneapi",
				end_point = FIM_ENDPOINT,
				model = FIM_MODEL,
				stream = true,
				optional = { max_tokens = 256, top_p = 0.9 },
			},
		},
	})
end

-- 使用virtual-text来显示提示的配置
M.virtual_text_config = {
	"milanglacier/minuet-ai.nvim",
	config = function()
		require("minuet").setup({
			virtualtext = {
				auto_trigger_ft = {},
				keymap = {
					-- accept whole completion
					accept = "<A-A>",
					-- accept one line
					accept_line = "<A-a>",
					-- accept n lines (prompts for number)
					-- e.g. "A-z 2 CR" will accept 2 lines
					accept_n_lines = "<A-z>",
					-- Cycle to prev completion item, or manually invoke completion
					prev = "<A-[>",
					-- Cycle to next completion item, or manually invoke completion
					next = "<A-]>",
					dismiss = "<A-e>",
				},
			},
		})
	end,
}

M.nvim_cmp_config = {
	"milanglacier/minuet-ai.nvim",
	config = function()
		setup_fim()
		require("blink-cmp").setup({
			keymap = {
				-- Manually invoke minuet completion.
				["<A-y>"] = require("minuet").make_blink_map(),
			},
			sources = {
				-- Enable minuet for autocomplete
				default = { "lsp", "path", "buffer", "snippets", "minuet" },
				-- For manual completion only, remove 'minuet' from default
				providers = {
					minuet = {
						name = "minuet",
						module = "minuet.blink",
						async = true,
						-- Should match minuet.config.request_timeout * 1000,
						-- since minuet.config.request_timeout is in seconds
						timeout_ms = 3000,
						score_offset = 50, -- Gives minuet higher priority among suggestions
					},
				},
			},
			-- Recommended to avoid unnecessary request
			completion = { trigger = { prefetch_on_insert = false } },
		})
	end,
	dependencies = {
		{ "hrsh7th/nvim-cmp" },
	},
}

M.blink_cmp_config = {
	"milanglacier/minuet-ai.nvim",
	config = function()
		require("blink-cmp").setup({
			keymap = {
				-- Manually invoke minuet completion.
				["<A-y>"] = require("minuet").make_blink_map(),
			},
			sources = {
				-- Enable minuet for autocomplete
				default = { "lsp", "path", "buffer", "snippets", "minuet" },
				-- For manual completion only, remove 'minuet' from default
				providers = {
					minuet = {
						name = "minuet",
						module = "minuet.blink",
						async = true,
						-- Should match minuet.config.request_timeout * 1000,
						-- since minuet.config.request_timeout is in seconds
						timeout_ms = 3000,
						score_offset = 50, -- Gives minuet higher priority among suggestions
					},
				},
			},
			-- Recommended to avoid unnecessary request
			completion = { trigger = { prefetch_on_insert = false } },
		})
	end,
	dependencies = {
		{ "Saghen/blink.cmp" },
	},
}

-- 自检命令：验证 one-api 网关的 FIM 端点是否可用（/v1/completions）
local function fim_check()
	local body = vim.json.encode({
		model = FIM_MODEL,
		prompt = "def add(a, b):\n    return a ",
		suffix = "\n\ndef sub(a, b):\n    return a - b",
		max_tokens = 32,
		stream = false,
	})
	vim.system({
		"curl", "-L", "-s",
		"-X", "POST", FIM_ENDPOINT,
		"-H", "Content-Type: application/json",
		"-H", "Accept: application/json",
		"-H", "Authorization: Bearer " .. fim_api_key(),
		"-w", "\\n[HTTP %{http_code}]\\n",
		"-d", body,
	}, { text = true }, function(obj)
		if obj.code ~= 0 then
			print("FIM 检查失败: curl exit=" .. obj.code .. " " .. (obj.stderr or ""))
			return
		end
		print(obj.stdout or "")
	end)
end

vim.api.nvim_create_user_command("MinuetFimCheck", fim_check, {})

return M
