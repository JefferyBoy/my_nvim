-- Copilot 代码补全（zbirenbaum/copilot.lua + copilot-cmp 接入 nvim-cmp）
-- 敏感内容过滤：与 fittencode 共用 utils/sensitive，命中时：
--   1. 不附着缓冲区到 copilot LSP（避免 textDocument/didOpen 把整个文件同步给服务器）
--   2. 不发起补全请求（api.get_completions 兜底，覆盖手动触发/cycling/cmp 路径）
--   3. cmp 源不可用（is_available 返回 false）
return {
	{
		"zbirenbaum/copilot.lua",
		cmd = "Copilot",
		event = "InsertEnter",
		opts = {
			-- 内联建议交给 copilot-cmp 在 cmp 菜单中展示，避免双份建议
			suggestion = { enabled = false },
			panel = { enabled = false },
		},
		config = function(_, opts)
			local sensitive = require("utils.sensitive")
			sensitive.setup()

			local copilot = require("copilot")
			copilot.setup(opts)

			local client = require("copilot.client")
			local orig_buf_attach = client.buf_attach
			function client.buf_attach(force, bufnr)
				bufnr = bufnr or vim.api.nvim_get_current_buf()
				if bufnr == 0 then
					bufnr = vim.api.nvim_get_current_buf()
				end
				if sensitive.check_buf(bufnr) then
					return
				end
				return orig_buf_attach(force, bufnr)
			end

			-- 兜底：所有补全请求都经过 api.get_completions*（含已附着缓冲区的再次请求）
			local api = require("copilot.api")
			for _, name in ipairs({ "get_completions", "get_completions_cycling" }) do
				local orig = api[name]
				api[name] = function(client, params, callback)
					if sensitive.check_buffer() then
						callback(nil, { completions = {} })
						return
					end
					return orig(client, params, callback)
				end
			end
		end,
	},
	{
		"zbirenbaum/copilot-cmp",
		dependencies = { "zbirenbaum/copilot.lua" },
		config = function()
			local src = require("copilot_cmp.source")
			local orig_is_available = src.is_available
			function src:is_available()
				if require("utils.sensitive").check_buffer() then
					return false
				end
				return orig_is_available(self)
			end
			require("copilot_cmp").setup()
		end,
	},
}
