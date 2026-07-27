local function get_gradlew(opts)
	return vim.fs.find("gradlew", { upward = true, type = "file", path = opts.dir })[1]
end

-- Function to run a shell command in the background
local function run_command_in_background(cmd, cwd, callback)
	local output = {}
	local job_id
	local on_stdout = function(_, data)
		if data then
			for _, line in ipairs(data) do
				if line ~= "" then -- Ignore empty strings (last data event)
					table.insert(output, line)
				end
			end
		end
	end
	local on_exit = function(_, code)
		if code == 0 then
			callback(table.concat(output, "\n"))
		else
			print("Command failed with exit code", code)
		end
	end
	-- Start the job
	job_id = vim.fn.jobstart(cmd, {
		on_stdout = on_stdout,
		on_exit = on_exit,
		stdout_buffered = true,
		cwd = cwd,
	})
	if job_id == 0 then
		print("Failed to run gradle command: Not executable")
	elseif job_id == -1 then
		print("Failed to run gradle command: Invalid arguments")
	end
end

return {
	cache_key = function(opts)
		return get_gradlew(opts)
	end,
	generator = function(opts, cb)
		local gradlew = get_gradlew(opts)
		if not gradlew then
			return "Not gradle project"
		end
		local cwd = vim.fs.dirname(gradlew)
		run_command_in_background("./gradlew tasks --all  | grep -E \"^[a-z].+:.+\" | cut -d ' ' -f1 | xargs", cwd, function(tasks_output)
			local ret = {}
			local gradle_tasks = {}

			for task in tasks_output:gmatch("[%w%_%-%:]+%s") do
				if task and not gradle_tasks[task] then
					gradle_tasks[task] = true
				end
			end

			gradle_tasks = vim.tbl_keys(gradle_tasks)
			table.sort(gradle_tasks)

			table.insert(ret, {
				name = "Gradle task",
				-- <C-x> <C-o>两个键前后按下后，才可以选择
				params = {
					tasks = {
						type = "enum",
						desc = "Select task(s)",
						choices = gradle_tasks,
						delimiter = " ",
						order = 1,
					},
					extra_params = {
						type = "string",
						desc = "Add extra parameter(s)",
						optional = true,
						order = 2,
					},
				},
				builder = function(params)
					local args = {}

					if type(params.tasks) == table then
						for _, task in ipairs(params.tasks) do
							table.insert(args, task)
						end
          elseif type(params.tasks) == string
							table.insert(args, params.tasks)
					end

					return {
						cmd = "./gradlew",
						args = args,
						cwd = cwd,
					}
				end,
				priority = 40,
			})
			cb(ret)
		end)
	end,
}
