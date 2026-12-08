-- 敏感内容检测：供各 AI 补全插件在发起请求前调用，
-- 避免密码、密钥等敏感信息发送到外部服务器。
-- 用法：
--   local sensitive = require("utils.sensitive")
--   sensitive.setup({ patterns = { ... }, throttle_ms = 200 })
--   if sensitive.check_buffer() then return end -- 当前缓冲区含敏感内容
local M = {}

-- 注意：vim.regex 为 nomagic 模式，? 需要写成 \?
local default_patterns = {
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
}

local regexes = nil
local throttle_ns = 200 * 1e6
local scan_cache = {}
local cleanup_done = false

---@param patterns string[]
local function build_regexes(patterns)
	local out = {}
	for _, p in ipairs(patterns) do
		out[#out + 1] = vim.regex(p)
	end
	return out
end

---@param lines string[]
local function scan_lines(lines)
	for _, line in ipairs(lines) do
		for _, r in ipairs(regexes) do
			if r:match_str(line) then
				return true
			end
		end
	end
	return false
end

---@param buf integer
local function scan_buffer(buf)
	local total = vim.api.nvim_buf_line_count(buf)
	local chunk = 500
	for start = 0, total - 1, chunk do
		local lines = vim.api.nvim_buf_get_lines(buf, start, math.min(start + chunk, total), false)
		if scan_lines(lines) then
			return true
		end
	end
	return false
end

---@param opts? { patterns?: string[], throttle_ms?: number }
function M.setup(opts)
	opts = opts or {}
	regexes = build_regexes(opts.patterns or default_patterns)
	throttle_ns = (opts.throttle_ms or 200) * 1e6
	scan_cache = {}
	if not cleanup_done then
		cleanup_done = true
		vim.api.nvim_create_autocmd("BufDelete", {
			callback = function(args)
				scan_cache[args.buf] = nil
			end,
		})
	end
end

---检查指定缓冲区是否含敏感内容（全量扫描，带 changedtick + 时间节流缓存）
---@param buf integer
---@return boolean
function M.check_buf(buf)
	if not regexes then
		M.setup()
	end
	local tick = vim.api.nvim_buf_get_changedtick(buf)
	local c = scan_cache[buf]
	local now = vim.uv.hrtime()
	if c and (c.tick == tick or now - c.scanned_at < throttle_ns) then
		return c.sensitive
	end
	local sensitive = scan_buffer(buf)
	scan_cache[buf] = { tick = tick, sensitive = sensitive, scanned_at = now }
	return sensitive
end

---检查当前缓冲区是否含敏感内容
---先查当前行（覆盖刚输入的内容），再走全量扫描缓存
---@return boolean
function M.check_buffer()
	if not regexes then
		M.setup()
	end
	if scan_lines({ vim.api.nvim_get_current_line() }) then
		return true
	end
	return M.check_buf(vim.api.nvim_get_current_buf())
end

return M
