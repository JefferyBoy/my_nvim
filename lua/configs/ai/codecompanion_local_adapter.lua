local M = {}

local oneapi_models = {}
local oneapi_current_model = "ds/deepseek-v4-flash"

local function fetch_models(callback)
	local api_key = vim.env.OMNIROUTE_API_KEY or ""
	vim.system({
		"curl",
		"-L",
		"-s",
		"-X",
		"GET",
		"http://localhost:20128/v1/models",
		"-H",
		"Accept: application/json",
		"-H",
		"Authorization: Bearer " .. api_key,
	}, { text = true }, function(obj)
		if obj.code == 0 then
			local ok, data = pcall(vim.json.decode, obj.stdout)
			if ok and data and data.data then
				local models = {}
				for _, item in ipairs(data.data) do
					table.insert(models, item.id)
				end
				table.sort(models)
				oneapi_models = models
				if #models > 0 and oneapi_current_model == "" then
					oneapi_current_model = models[1]
				end
				if callback then
					callback(models)
				end
			end
		end
	end)
end

fetch_models()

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
						oneapi_current_model = selection.value
						print("model changed: " .. oneapi_current_model)
            -- 修改到codecompanion的chat中
						local chat = require("codecompanion.interactions.chat").buf_get_chat(0)
						if chat then
							chat:change_model({ model = oneapi_current_model })
						end
					end
				end)
				return true
			end,
		})
		:find()
end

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
