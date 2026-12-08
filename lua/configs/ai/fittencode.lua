return {
	"luozhiya/fittencode.nvim",
	opts = {
		-- 键位：fittencode 默认把 <Tab> 绑成"接受建议"，会和 cmp 用 <Tab> 切下一项冲突。
		-- 这里把 inline 组的 <Tab> 解绑；<C-Right> 接受当前行，<C-Down> 接受整个建议。
		keymaps = {
			inline = {
				["<Tab>"] = false,
				["<C-Right>"] = "accept_line",
				["<C-Down>"] = "accept_suggestion",
			},
		},
		-- 关闭项目感知补全，避免项目内容相关请求发到服务器
		use_project_completion = { open = "off" },
		sensitive_check = {
			enabled = true,
			-- 插件对 ≤200KB 的文件会把整个文件内容作为补全上下文发送，
			-- 因此触发补全前对全文件做敏感内容扫描（带 changedtick + 时间节流缓存）
			throttle_ms = 200,
			patterns = {
				"\\cpassword\\s*[=:]",
				"\\cpasswd\\s*[=:]",
				"\\csecret\\s*[=:]",
				"\\capi[-_]\\?key\\s*[=:]",
				"\\caccess[-_]\\?key\\s*[=:]",
				"\\cprivate[-_]\\?key\\s*[=:]",
				"\\csecret[-_]\\?key\\s*[=:]",
				"\\cauth[-_]\\?token\\s*[=:]",
				"\\ctoken\\s*[=:]",
				"\\cTOKEN\\s*[=:]",
				"\\c-----BEGIN",
				"\\csk-\\s*[=:]",
				"\\cSK=\\s*[=:]",
				"\\cBEGIN [A-Z ]*PRIVATE KEY",
			},
		},
	},
	config = function(_, opts)
		require("fittencode").setup(opts)

		local check = opts.sensitive_check
		if not (check and check.enabled) then
			return
		end

		local sensitive = require("utils.sensitive")
		sensitive.setup({
			patterns = check.patterns,
			throttle_ms = check.throttle_ms,
		})

		-- 补全请求统一经过 trigger_inline_suggestion，在此拦截敏感内容
		local Promise = require("fittencode.fn.promise")
		local Controller = require("fittencode.inline.controller")
		local original = Controller.trigger_inline_suggestion
		function Controller:trigger_inline_suggestion(options)
			if sensitive.check_buffer() then
				self:terminate_session()
				return Promise.rejected({ _type = "user_abort" })
			end
			return original(self, options)
		end
	end,
}
