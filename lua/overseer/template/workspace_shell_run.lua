local MAX_DEPTH = 5

--- 递归查找目录下最多 MAX_DEPTH 级的 shell 脚本，跳过隐藏目录和隐藏文件（如 .git、.venv）
---@param dir string
---@param depth integer
---@return string[]
local function find_shell_scripts(dir, depth)
	local ret = {}
	for name, type_ in vim.fs.dir(dir) do
		if vim.startswith(name, ".") then
			-- 跳过隐藏文件/目录
		elseif type_ == "file" and name:match("%.sh$") then
			table.insert(ret, vim.fs.joinpath(dir, name))
		elseif type_ == "directory" and depth > 0 then
			vim.list_extend(ret, find_shell_scripts(vim.fs.joinpath(dir, name), depth - 1))
		end
	end
	return ret
end

---@type overseer.TemplateFileProvider
return {
	generator = function(opts, cb)
		local scripts = find_shell_scripts(opts.dir, MAX_DEPTH)
		table.sort(scripts)

		local ret = {}
		for _, script in ipairs(scripts) do
			local s = script
			local rel = s:sub(#opts.dir + 2)
			table.insert(ret, {
				name = string.format("Shell: %s", rel),
				builder = function()
					return {
						cmd = { "bash", s },
						cwd = vim.fs.dirname(s),
						components = { "default" },
					}
				end,
			})
		end
		cb(ret)
	end,
}
