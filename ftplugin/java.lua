local function is_aosp_dir(dir)
	local sub_dir_frameworks = vim.fs.find("frameworks", { upward = true, type = "dir", path = dir })[1]
	if not sub_dir_frameworks then
		return false
	end
	-- frameworks 的同级目录都在其父目录下
	local aosp_root = vim.fs.dirname(sub_dir_frameworks)
	local required_dirs = { "packages", "system", "bionic", "art", "kernel", "hardware", "device" }
	for _, name in ipairs(required_dirs) do
		local found = vim.fs.find(name, { upward = false, type = "dir", path = aosp_root })[1]
		if not found then
			return false
		end
	end
	return true
end

local config = {}
if is_aosp_dir(vim.fn.getcwd()) then
  config = require("configs.lsp-jdtls").config_eclipse
else
  config = require("configs.lsp-jdtls").config
end

require("jdtls").start_or_attach(config)
