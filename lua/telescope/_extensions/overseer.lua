local has_telescope, telescope = pcall(require, "telescope")
if not has_telescope then
  error("This plugin requires nvim-telescope/telescope.nvim")
end

local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")
local finders = require("telescope.finders")
local pickers = require("telescope.pickers")
local previewers = require("telescope.previewers")
local conf = require("telescope.config").values
local entry_display = require("telescope.pickers.entry_display")

local overseer = require("overseer")
local template = require("overseer.template")
local task_list = require("overseer.task_list")
local constants = require("overseer.constants")

local M = {}

-- 获取搜索参数
local function get_search_params()
  local dir = vim.fn.getcwd()
  if vim.bo.buftype == "" then
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname ~= "" then
      dir = vim.fn.fnamemodify(bufname, ":p:h")
    end
  end
  return {
    dir = dir,
    filetype = vim.bo.filetype,
  }
end

-- 标签到显示名称映射
local tag_names = {
  [constants.TAG.BUILD] = "BUILD",
  [constants.TAG.RUN] = "RUN",
  [constants.TAG.TEST] = "TEST",
  [constants.TAG.CLEAN] = "CLEAN",
}

-- 创建模板条目
local function make_template_entry(opts)
  opts = opts or {}
  local displayer = entry_display.create({
    separator = " ",
    items = {
      { width = 7 },
      { remaining = true },
    },
  })

  local function make_display(entry)
    local tmpl = entry.value
    local tag_str = ""
    if tmpl.tags and tmpl.tags[1] then
      tag_str = string.format("[%s]", tag_names[tmpl.tags[1]] or tmpl.tags[1])
    end
    return displayer({
      { tag_str, "Constant" },
      tmpl.name,
    })
  end

  return function(tmpl)
    return {
      value = tmpl,
      display = make_display,
      ordinal = tmpl.name,
      name = tmpl.name,
    }
  end
end

-- 运行选中的模板
local function run_template(prompt_bufnr)
  local selection = action_state.get_selected_entry()
  actions.close(prompt_bufnr)
  if not selection then
    return
  end
  local tmpl = selection.value
  local search_opts = get_search_params()
  template.build_task(tmpl, { search = search_opts, params = {} }, function(_, task)
    if task then
      task:start()
    end
  end)
end

-- Telescope picker: 搜索并运行任务模板
M.run = function(opts)
  opts = opts or {}
  local search_opts = get_search_params()

  -- 先预热缓存（异步，不阻塞）
  overseer.preload_task_cache(search_opts)

  template.list(search_opts, function(templates)
    templates = vim.tbl_filter(function(tmpl)
      return not tmpl.hide
    end, templates)

    if #templates == 0 then
      vim.notify("No task templates found", vim.log.levels.WARN)
      return
    end

    pickers
      .new(opts, {
        prompt_title = "Run Task",
        finder = finders.new_table({
          results = templates,
          entry_maker = make_template_entry(opts),
        }),
        sorter = conf.generic_sorter(opts),
        attach_mappings = function(prompt_bufnr, map)
          -- <CR> 运行任务
          actions.select_default:replace(function()
            run_template(prompt_bufnr)
          end)
          -- <C-a> 在运行后打开操作面板
          map("i", "<C-a>", function()
            local selection = action_state.get_selected_entry()
            actions.close(prompt_bufnr)
            if not selection then
              return
            end
            local tmpl = selection.value
            template.build_task(tmpl, { search = search_opts, params = {} }, function(_, task)
              if task then
                task:start()
                overseer.run_action(task)
              end
            end)
          end)
          return true
        end,
      })
      :find()
  end)
end

-- 创建已存在任务条目
local function make_task_entry(opts)
  local status_hl = {
    PENDING = "OverseerPENDING",
    RUNNING = "OverseerRUNNING",
    SUCCESS = "OverseerSUCCESS",
    CANCELED = "OverseerCANCELED",
    FAILURE = "OverseerFAILURE",
    DISPOSED = "OverseerDISPOSED",
  }

  local displayer = entry_display.create({
    separator = " ",
    items = {
      { width = 10 },
      { remaining = true },
    },
  })

  local function make_display(entry)
    local task = entry.value
    return displayer({
      { task.status, status_hl[task.status] or "Normal" },
      task.name,
    })
  end

  return function(task)
    return {
      value = task,
      display = make_display,
      ordinal = task.name .. " " .. task.status,
      name = task.name,
    }
  end
end

-- 对已存在任务执行操作
local function task_action(prompt_bufnr)
  local selection = action_state.get_selected_entry()
  actions.close(prompt_bufnr)
  if selection then
    overseer.run_action(selection.value)
  end
end

-- Telescope picker: 查看/操作已存在的任务
M.tasks = function(opts)
  opts = opts or {}
  local tasks = task_list.list_tasks({
    unique = true,
    sort = task_list.sort_finished_recently,
    include_ephemeral = true,
  })

  if #tasks == 0 then
    vim.notify("No tasks available", vim.log.levels.WARN)
    return
  end

  pickers
    .new(opts, {
      prompt_title = "Tasks",
      finder = finders.new_table({
        results = tasks,
        entry_maker = make_task_entry(opts),
      }),
      sorter = conf.generic_sorter(opts),
      previewer = previewers.new_buffer_previewer({
        title = "Task Output",
        get_buffer_by_name = function(_, entry)
          return "overseer:" .. entry.value.id
        end,
        define_preview = function(self, entry)
          local task = entry.value
          local ok, output = pcall(task.get_output, task, 100)
          local lines = {}
          table.insert(lines, string.format("Task: %s", task.name))
          table.insert(lines, string.format("Status: %s", task.status))
          local cmd_str = type(task.cmd) == "table" and table.concat(task.cmd, " ") or tostring(task.cmd)
          table.insert(lines, string.format("CMD: %s", cmd_str))
          table.insert(lines, string.rep("-", 40))
          if ok and output then
            vim.list_extend(lines, output)
          end
          vim.api.nvim_buf_set_lines(self.state.bufnr, 0, -1, false, lines)
        end,
      }),
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          task_action(prompt_bufnr)
        end)
        -- <C-r> 重启任务
        map("i", "<C-r>", function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          if selection then
            selection.value:restart()
          end
        end)
        -- <C-d> 删除/处置任务
        map("i", "<C-d>", function()
          local selection = action_state.get_selected_entry()
          if selection then
            selection.value:dispose()
          end
          -- 刷新 picker
          local current_picker = action_state.get_current_picker(prompt_bufnr)
          local new_tasks = task_list.list_tasks({
            unique = true,
            sort = task_list.sort_finished_recently,
            include_ephemeral = true,
          })
          current_picker:refresh(
            finders.new_table({ results = new_tasks, entry_maker = make_task_entry(opts) }),
            { reset_prompt = false }
          )
        end)
        return true
      end,
    })
    :find()
end

return telescope.register_extension({
  exports = {
    run = M.run,
    tasks = M.tasks,
  },
})
