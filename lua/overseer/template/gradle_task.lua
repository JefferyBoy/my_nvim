-- Gradle 任务模板提供器
-- 在打开含 gradlew 的项目时，自动运行 `./gradlew tasks --all --console=plain`
-- 解析输出并按 gradle 的 group（Build / Verification / Other 等）生成对应模板，
-- 每个 task 一个独立模板，命名格式 `Gradle / <Group> / <task>`。
-- - Other group 里仅保留 assemble<Variant> 系列任务，过滤掉 analyze/compile/merge
--   等 variant 爆炸的中间产物任务。
-- - gradle 的 group 会映射到 overseer TAG（如 Build → TAG.BUILD），
--   可通过 `OverseerRun BUILD` 等命令过滤。
-- 解析结果按 gradlew 路径缓存，同项目下复用。

local constants = require("overseer.constants")
local overseer = require("overseer")
local TAG = constants.TAG

-- 把 gradle 的 group 名映射到 overseer TAG（用于 OverseerRun BUILD 等过滤命令）
local GROUP_TO_TAGS = {
  ["Build"] = { TAG.BUILD },
  ["Build Setup"] = { TAG.BUILD },
  ["Verification"] = { TAG.TEST },
  ["Application"] = { TAG.RUN },
}

---@param opts overseer.SearchParams
---@return nil|string
local function get_gradlew(opts)
  return vim.fs.find("gradlew", { upward = true, type = "file", path = opts.dir })[1]
end

-- 解析 `gradle tasks --all --console=plain` 的输出
-- 返回 { [group] = { { full = , short = , desc =  }, ... } }
-- 真实输出结构：
--   1. 大量 daemon 启动/配置日志（必须跳过，否则日志行会被误判为任务）
--   2. "---\nTasks runnable from root project 'XXX'\n---" 标记任务列表开始
--   3. 每个 group 由 "Xxx tasks\n-----" 标题+分隔线开头
--   4. 任务行两种格式：
--      a) "app:assemble - Assemble main outputs..."  (带描述，子项目带前缀)
--      b) "compileDebugSources"                       (无描述)
--   5. "Other tasks" group 是 variant 爆炸区域（2500+ 个任务），但其中
--      assemble<Variant> 系列任务（assembleDebug/assembleDemo1Debug 等）
--      是用户构建不同 variant 时需要的，需保留；其余（analyze*/compile*/merge*/
--      generate*/process* 等）是中间产物任务，几乎不会手动运行，过滤掉。
--   6. 任务列表结束后会出现 "To see all tasks..." / "BUILD SUCCESSFUL" 等总结行
-- 用 `--all` 是为了包含子项目 task（前 8 个 group 里有 app:/ConnectionSdk: 前缀的任务）。

-- 判断 Other group 里的任务是否需要保留
-- 只保留 assemble<Variant> 系列（assembleDebug / assembleDemo1Debug / assembleRelease 等）
-- full 形如 "app:assembleDebug" / "ConnectionSdkDemo:assembleDemo1Debug" / "assembleDebug"
local function should_keep_other_task(full)
  local short = full:match(":([^:]+)$") or full
  -- 必须以 "assemble" 开头，且后面跟 Variant 名（首字母大写或为空，如 assemble / assembleDebug）
  return short:match("^assemble[A-Z]?.*$") ~= nil
end

local function parse_gradle_tasks(output)
  local groups = {}
  local current_group = "Other"
  local in_task_section = false
  local prev_line = ""

  for line in vim.gsplit(output, "\n") do
    line = line:gsub("%s+$", "")
    local trimmed = line:gsub("^%s+", "")

    -- 只在看到 "Tasks runnable from root project" 后才开始解析，
    -- 跳过前面所有 daemon 启动日志和配置日志
    if not in_task_section then
      if trimmed:match("^Tasks runnable from root project") then
        in_task_section = true
      end
      prev_line = line
      goto continue
    end

    if trimmed == "" then
      -- 空行保持当前 group
    elseif trimmed:match("^%-+$") then
      -- 分隔线：若前一行是 "Xxx tasks" 形式则切换 group
      local title = prev_line:gsub("^%s+", ""):gsub("%s+$", "")
      if title:match("tasks$") then
        current_group = title:gsub("%s+tasks$", "")
      end
    elseif trimmed:match("^>") then
      -- gradle 进度行（> Task :xxx）跳过
    else
      -- 任务行两种格式：
      --   A) taskname - description  (taskname 允许字母数字下划线连字符冒号)
      --   B) 仅 taskname 独占一行
      local taskname, desc = trimmed:match("^([%w_%-:]+)%s+%-%s+(.+)$")
      if not taskname then
        if trimmed:match("^[%w_%-:]+$") then
          taskname = trimmed
          desc = ""
        end
      end
      -- 任务名必须以字母开头（gradle 任务名规则），过滤掉残留的日志噪声
      if taskname and taskname:match("^[A-Za-z]") then
        -- Other group 里只保留 assemble<Variant> 系列任务
        if current_group == "Other" and not should_keep_other_task(taskname) then
          prev_line = line
          goto continue
        end
        -- taskname 形如 "app:build" / "ConnectionSdk:build" / "build"
        local short = taskname:match(":([^:]+)$") or taskname
        groups[current_group] = groups[current_group] or {}
        local exists = false
        for _, t in ipairs(groups[current_group]) do
          if t.full == taskname then
            exists = true
            break
          end
        end
        if not exists then
          table.insert(groups[current_group], {
            full = taskname,
            short = short,
            desc = desc or "",
          })
        end
      end
    end
    prev_line = line
    ::continue::
  end

  return groups
end

---@type overseer.TemplateFileProvider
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

    overseer.builtin.system(
      { "./gradlew", "tasks", "--all", "--console=plain" },
      {
        cwd = cwd,
        text = true,
        env = { ["LANG"] = "C.UTF-8" },
      },
      vim.schedule_wrap(function(out)
        if out.code ~= 0 then
          return cb(out.stderr or out.stdout or "Error running 'gradlew tasks'")
        end

        local groups = parse_gradle_tasks(out.stdout)
        local ret = {}

        -- 按 group 名排序，保证 UI 中顺序稳定
        local group_names = vim.tbl_keys(groups)
        table.sort(group_names)

        for _, group in ipairs(group_names) do
          local tasks = groups[group]
          table.sort(tasks, function(a, b)
            return a.short < b.short
          end)

          for _, task in ipairs(tasks) do
            -- 多模块项目里 full 可能是 ":sub:build"，去掉前导冒号作为显示名
            local display = task.full:gsub("^:", "")
            table.insert(ret, {
              name = string.format("Gradle / %s / %s", group, display),
              desc = task.desc,
              tags = GROUP_TO_TAGS[group],
              params = {
                extra_params = {
                  type = "string",
                  desc = "Add extra parameter(s)",
                  optional = true,
                  order = 1,
                },
              },
              builder = function(params)
                local args = { task.full }
                if params.extra_params and params.extra_params ~= "" then
                  for p in params.extra_params:gmatch("%S+") do
                    table.insert(args, p)
                  end
                end
                return {
                  cmd = "./gradlew",
                  args = args,
                  cwd = cwd,
                }
              end,
            })
          end
        end

        cb(ret)
      end)
    )
  end,
}
