local M = {}

local aliyun_bailian_models = {
	"qwen-plus",
	"qwen-max",
	"qwen-turbo",
	"qwen-long",
	"qwen-coder-plus",
	"qwen3-max",
	"qwen3-coder-plus",
	"qwen-72b-chat",
	"qwen-14b-chat",
	"deepseek-r1",
	"deepseek-v3",
	"deepseek-v3.1",
	"deepseek-v3.2-exp",
	"deepseek-r1-distill-qwen-7b",
	"deepseek-r1-distill-llama-8b",
	"deepseek-r1-distill-qwen-14b",
	"deepseek-r1-distill-qwen-32b",
	"deepseek-r1-distill-llama-70b",
	"qwen2.5-coder-32b-instruct",
	"qwen2.5-coder-14b-instruct",
	"llama3.3-70b-instruct",
	"llama3.1-405b-instruct",
	"baichuan2-turbo",
	"baichuan2-13b-chat-v1",
	"chatglm3-6b",
	"chatglm3-6b-v2",
	"abab6.5g-chat",
	"abab6.5t-chat",
	"abab6.5s-chat",
	"ziya-llama-13b-v1",
	"belle-llama-13b-2m-v1",
	"chatyuan-large-v2",
}
local siliconflow_models = {
	"deepseek-ai/DeepSeek-R1",
	"deepseek-ai/DeepSeek-V3",
	"Pro/deepseek-ai/DeepSeek-R1",
	"Pro/deepseek-ai/DeepSeek-V3",
	"deepseek-ai/DeepSeek-R1-Distill-Llama-70B",
	"deepseek-ai/DeepSeek-R1-Distill-Qwen-32B",
	"Qwen/Qwen2.5-Coder-32B-Instruct",
	"Qwen/Qwen2-VL-72B-Instruct",
}
local deepseek_models = {
	"deepseek-chat",
	"deepseek-reasoner",
}
local bytedance_models = {
	"Doubao-pro-32k",
	"Doubao-pro-128k",
	"Doubao-pro-256k",
	"Doubao-lite-32k",
	"Doubao-lite-128k",
	"ark-code-latest",
}
local xunfei_models = {
	"Spark-Lite",
	"Spark-Pro",
	"Spark-Pro-128K",
	"Spark-Max",
	"Spark-Max-32K",
	"Spark-4.0-Ultra",
}
local yi_models = {
	"yi-lightning",
	"yi-large",
	"yi-large-turbo",
	"yi-medium",
}
local zhipu_models = {
	"glm-4-plus",
	"glm-4.6",
	"glm-4.7",
}
local gemini_models = {
	"gemini-2.5-pro",
	"gemini-2.5-flash",
	"gemini-2.5-flash-lite",
	"gemini-3-pro-preview",
}
local openai_models = {
	"gpt-3.5-turbo",
	"gpt-4",
	"gpt-4o",
	"gpt-4-turbo",
	"gpt-4o-mini",
	"gpt-5.1-2025-11-13",
	"gpt-5-2025-08-07",
	"gpt-5-mini-2025-08-07",
}
local openrouter_models = {
	"openai/gpt-3.5-turbo",
	"openai/chatgpt-4o-latest",
	"openai/o1",
	"openai/o3-mini",
	"google/gemini-2.0-flash-001",
	"google/gemini-2.0-flash-thinking-exp:free",
	"google/gemini-2.0-flash-lite-preview-02-05:free",
	"google/gemini-2.0-pro-exp-02-05:free",
	"google/gemini-flash-1.5-8b",
	"google/gemini-3-pro-preview",
	"google/gemini-3-pro-image-preview",
	"anthropic/claude-3.5-sonnet",
	"anthropic/claude-3.5-haiku",
	"google/gemma-3-27b-it:free",
	"anthropic/claude-sonnet-4.5",
	"anthropic/claude-3.7-sonnet",
	"openai/gpt-5-mini",
	"openai/gpt-5",
	"openai/gpt-5.1",
	"openai/gpt-5.1-chat",
	"openai/gpt-5.2",
	"openai/gpt-5.2-chat",
	"x-ai/grok-4-fast",
	"X-ai/grok-code-fast-1",
	"x-ai/grok-4",
	"google/gemini-2.5-pro",
	"x-ai/grok-3",
	"anthropic/claude-sonnet-4",
	"google/gemma-3n-e4b-it:free",
	"google/gemma-3n-e4b-it",
}

-- 模型列表
local oneapi_models = {}
for _, model in ipairs(aliyun_bailian_models) do
	table.insert(oneapi_models, "阿里百炼: " .. model)
end
for _, model in ipairs(siliconflow_models) do
	table.insert(oneapi_models, "硅基流动: " .. model)
end
for _, model in ipairs(deepseek_models) do
	table.insert(oneapi_models, "深度求索: " .. model)
end
for _, model in ipairs(bytedance_models) do
	table.insert(oneapi_models, "字节火山: " .. model)
end
for _, model in ipairs(xunfei_models) do
	table.insert(oneapi_models, "讯飞星火: " .. model)
end
for _, model in ipairs(yi_models) do
	table.insert(oneapi_models, "零一万物: " .. model)
end
for _, model in ipairs(zhipu_models) do
	table.insert(oneapi_models, "智谱AI: " .. model)
end
for _, model in ipairs(openrouter_models) do
	table.insert(oneapi_models, "OpenRouter: " .. model)
end
for _, model in ipairs(gemini_models) do
	table.insert(oneapi_models, "Gemini: " .. model)
end
for _, model in ipairs(openai_models) do
	table.insert(oneapi_models, "OpenAI: " .. model)
end

-- 当前使用的模型
local oneapi_current_model = "deepseek-chat"

local oneapi_change_models_default = function()
	local models = vim.deepcopy(oneapi_models)
	vim.ui.select(models, { prompt = "切换AI模型(" .. oneapi_current_model .. ")" }, function(selected)
		if selected ~= nil then
			selected = selected:gsub(".*: ", "")
			oneapi_current_model = selected
		end
	end)
end

-- 切换模型使用telescope选择
local function change_models(opts)
	local telescope = require("telescope")
	local finders = require("telescope.finders")
	local pickers = require("telescope.pickers")
	local sorters = require("telescope.sorters")
	local actions = require("telescope.actions")
	local action_state = require("telescope.actions.state")

	opts = opts or {}
	pickers
		.new(opts, {
			prompt_title = "切换AI模型(" .. oneapi_current_model .. ")",
			finder = finders.new_table({
				results = oneapi_models,
				entry_maker = function(entry)
					return {
						value = entry,
						display = entry,
						ordinal = entry,
					}
				end,
			}),
			sorter = sorters.get_generic_fuzzy_sorter(),
			attach_mappings = function(prompt_bufnr, map)
				actions.select_default:replace(function()
					local selection = action_state.get_selected_entry()
					actions.close(prompt_bufnr)
					if selection then
						oneapi_current_model = selection.value:gsub(".*: ", "")
					end
				end)
				return true
			end,
		})
		:find()
end

-- 创建命令，用于修改当前使用的模型
vim.api.nvim_create_user_command("CodeCompanionChangeModel", function()
	change_models()
end, {})

M.get_current_model = function()
	return oneapi_current_model
end
M.get_models = function()
	return oneapi_models
end
return M
