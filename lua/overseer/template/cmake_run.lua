local function get_cmakelists(opts)
	return vim.fs.find("CMakeLists.txt", { upward = true, type = "file", path = opts.dir })[1]
end

return {
	cache_key = function(opts)
		return get_cmakelists(opts)
	end,
	generator = function(opts, cb)
		if vim.fn.executable("cmake") == 0 then
			return 'Command "cmake" not found'
		end
		local cmakelists = get_cmakelists(opts)
		if not cmakelists then
			return "No CMakeLists.txt found"
		end
		local cwd = vim.fs.dirname(cmakelists)
		cb({
			{
				name = "cmake run",
				params = {
					target = {
						type = "string",
						name = "Target",
						order = 1,
						optional = false,
						default = "app",
					},
					args = {
						type = "list",
						delimiter = " ",
						name = "Arguments",
						order = 2,
						optional = true,
					},
				},
				builder = function(params)
					return {
						cmd = { "./build/" .. params.target },
						args = params.args,
						cwd = cwd,
						components = {
							{
								"on_output_quickfix",
								set_diagnostics = true,
								open = true,
							},
							"on_result_diagnostics",
							"default",
						},
					}
				end,
			},
		})
	end,
}
