local M = {}

-- one-api 网关配置（走 /v1/chat/completions，用 FIM 标签提示词做中间补全）
local API_URL = "https://api.deepseek.com/beta/completions"
local API_MODEL = "deepseek-v4-flash"

M.config = {
	"tzachar/cmp-ai",
	dependencies = {
		"hrsh7th/nvim-cmp",
		"nvim-lua/plenary.nvim",
	},
	config = function()
		-- 注意：配置入口是 config 模块的冒号方法，不是 require("cmp_ai").setup()
		-- （后者不带参数，只注册源，忽略配置）
		require("cmp_ai.config"):setup({
			max_lines = 1000,
			provider = "openai",
			provider_options = {
				model = API_MODEL,
				url = API_URL,
				api_key = vim.env.DS_API_KEY,
				temperature = 0.1,
			},
		})
	end,
}

return M
