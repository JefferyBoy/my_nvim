require("base.environment")
require("base.options")
require("base.lazy")
require("base.mappings")
require("configs.neovide")

-- 当如果有终端类型的buffer的时候，进入insert模式
if vim.api.nvim_buf_get_option(0, "buftype") == "terminal" then
	vim.defer_fn(function()
		vim.cmd("startinsert")
	end, 200)
end

-- 设置文件类型检测
-- vim.cmd([[
--   au BufRead,BufNewFile *.log set filetype=android_log
-- ]])

-- 设置寄存器，避免使用st终端时使用ctrl+r读取寄存器时卡死
-- 原因：wl-parse命令卡死，需要向剪贴板写入内容后才正常
-- if os.getenv("WAYLAND_DISPLAY") then
-- 	vim.fn.setreg("0", "nvim")
-- 	vim.fn.setreg("+", "nvim")
-- end
