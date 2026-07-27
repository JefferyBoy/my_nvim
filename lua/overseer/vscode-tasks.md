# VSCode tasks.json 完整写法指南（适用于 overseer.nvim）

overseer.nvim 支持读取项目根目录下的 `.vscode/tasks.json` 文件来自动创建任务，兼容 VSCode 的任务配置格式。本文档详细说明所有可用参数及用法。

---

## 一、文件基本结构

tasks.json 必须放置在项目根目录的 `.vscode/` 文件夹下，基本结构如下：

```json
{
  "version": "2.0.0",
  "tasks": [
    // 任务列表
  ],
  "inputs": [
    // 可选：用户输入参数定义
  ]
}
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `version` | string | 是 | 必须为 `"2.0.0"` |
| `tasks` | array | 是 | 任务定义数组 |
| `inputs` | array | 否 | 用户输入参数定义，用于任务运行前动态获取参数 |

---

## 二、任务基础字段详解

每个任务对象支持以下字段：

### 2.1 核心字段

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `label` | string | 是 | 任务的唯一标识名称，显示在任务列表中 |
| `type` | string | 是 | 任务类型，常用值：`"shell"`、`"process"` |
| `command` | string | 是 | 要执行的命令，可以是可执行文件路径或 shell 命令 |
| `args` | array | 否 | 传递给命令的参数数组 |
| `options` | object | 否 | 执行选项（工作目录、环境变量等） |
| `dependsOn` | string/array | 否 | 依赖的其他任务，执行本任务前先执行依赖任务 |
| `dependsOrder` | string | 否 | 多依赖执行顺序：`"parallel"`（并行，默认）或 `"sequence"`（串行） |
| `group` | string/object | 否 | 任务分组：`"build"`、`"test"`、`"none"`，可标记为默认任务 |
| `presentation` | object | 否 | 终端显示配置 |
| `problemMatcher` | array/string | 否 | 问题匹配器，用于解析输出中的错误/警告 |
| `isBackground` | boolean | 否 | 是否为后台任务（默认 false） |
| `runOptions` | object | 否 | 运行配置 |
| `detail` | string | 否 | 任务描述，显示在任务列表中 |
| `hide` | boolean | 否 | 是否在任务列表中隐藏（overseer 扩展） |

---

### 2.2 type 字段说明

- **`"shell"`**：命令在 shell 中执行，支持 shell 特性（管道、重定向、变量展开等），默认使用系统 shell。
- **`"process"`**：直接作为进程启动，不经过 shell，性能更好但不支持 shell 语法。

---

### 2.3 options 字段

```json
"options": {
  "cwd": "${workspaceFolder}",       // 工作目录，默认是项目根目录
  "env": {                           // 环境变量
    "NODE_ENV": "development",
    "PATH": "${env:PATH}:/custom/bin"
  },
  "shell": {                         // 仅 type=shell 时有效
    "executable": "zsh",             // 指定 shell 可执行文件
    "args": ["-c"]                   // shell 参数
  }
}
```

---

### 2.4 presentation 字段

控制任务运行时终端的行为：

```json
"presentation": {
  "reveal": "always",          // 何时显示终端：always（默认）、silent、never
  "focus": false,              // 运行后是否聚焦到终端
  "panel": "shared",           // 面板共享方式：shared（共享，默认）、dedicated（专用）、new（新建）
  "showReuseMessage": true,    // 显示"终端将被重用"提示
  "clear": false,              // 运行前是否清空终端
  "close": false,              // 任务结束后是否关闭终端（overseer 支持）
  "echo": true                 // 是否在终端回显命令（overseer 支持）
}
```

---

### 2.5 group 字段

```json
// 简单写法
"group": "build"

// 标记为默认构建/测试任务（Ctrl+Shift+B 运行默认构建任务）
"group": {
  "kind": "build",
  "isDefault": true
}
```

---

### 2.6 runOptions 字段

```json
"runOptions": {
  "runOn": "default",          // 运行时机：default（手动触发，默认）、folderOpen（打开文件夹自动运行）
  "instanceLimit": 1,          // 最大并发实例数（overseer 支持）
  "reevaluateOnRerun": true    // 重跑时是否重新计算变量
}
```

---

## 三、变量替换

tasks.json 支持预定义变量，会在任务运行时自动替换：

| 变量 | 说明 |
|------|------|
| `${workspaceFolder}` | 项目根目录路径 |
| `${workspaceFolderBasename}` | 项目根目录名称（不含路径） |
| `${file}` | 当前打开文件的完整路径 |
| `${fileDirname}` | 当前打开文件所在目录 |
| `${fileBasename}` | 当前打开文件名（含扩展名） |
| `${fileBasenameNoExtension}` | 当前打开文件名（不含扩展名） |
| `${fileExtname}` | 当前打开文件扩展名 |
| `${relativeFile}` | 当前打开文件相对于工作区的路径 |
| `${relativeFileDirname}` | 当前打开文件目录相对于工作区的路径 |
| `${lineNumber}` | 当前光标所在行号 |
| `${selectedText}` | 当前选中的文本 |
| `${execPath}` | Neovim 可执行文件路径 |
| `${env:PATH}` | 环境变量，如 `${env:HOME}`、`${env:USER}` |
| `${config:name}` | Neovim 配置变量（如 `${config:mapleader}`） |
| `${input:variableName}` | 引用 inputs 中定义的用户输入 |
| `${command:commandName}` | 执行 Neovim 命令并获取返回值 |
| `${defaultBuildTask}` | 默认构建任务的 label |

---

## 四、从简单到复杂：任务示例

### 4.1 最简单的任务

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "echo hello",
      "type": "shell",
      "command": "echo 'Hello World'"
    }
  ]
}
```

---

### 4.2 带参数的任务

```json
{
  "label": "列出当前目录",
  "type": "shell",
  "command": "ls",
  "args": ["-la", "${workspaceFolder}"]
}
```

带空格的参数直接作为数组元素即可，不需要额外加引号：

```json
{
  "label": "编译单个文件",
  "type": "shell",
  "command": "gcc",
  "args": [
    "${file}",
    "-o",
    "${fileDirname}/${fileBasenameNoExtension}",
    "-g",
    "-Wall"
  ]
}
```

---

### 4.3 指定工作目录和环境变量

```json
{
  "label": "npm 构建",
  "type": "shell",
  "command": "npm run build",
  "options": {
    "cwd": "${workspaceFolder}/frontend",
    "env": {
      "NODE_ENV": "production"
    }
  }
}
```

---

### 4.4 CMake 构建任务

```json
{
  "label": "CMake 配置",
  "type": "shell",
  "command": "cmake",
  "args": [
    "-S",
    "${workspaceFolder}",
    "-B",
    "${workspaceFolder}/build",
    "-DCMAKE_BUILD_TYPE=Debug"
  ],
  "detail": "配置 CMake 项目"
},
{
  "label": "CMake 构建",
  "type": "shell",
  "command": "cmake",
  "args": [
    "--build",
    "${workspaceFolder}/build",
    "-j4"
  ],
  "group": {
    "kind": "build",
    "isDefault": true
  },
  "detail": "构建项目"
},
{
  "label": "CMake 运行",
  "type": "shell",
  "command": "${workspaceFolder}/build/myapp",
  "args": [],
  "dependsOn": ["CMake 构建"]
}
```

---

### 4.5 后台任务（开发服务器）

```json
{
  "label": "启动开发服务器",
  "type": "shell",
  "command": "npm run dev",
  "isBackground": true,
  "options": {
    "cwd": "${workspaceFolder}/frontend"
  },
  "presentation": {
    "reveal": "always",
    "panel": "dedicated"
  },
  "problemMatcher": {
    "owner": "custom",
    "pattern": {
      "regexp": "."
    },
    "background": {
      "activeOnStart": true,
      "beginsPattern": "starting server",
      "endsPattern": "server started|listening on"
    }
  }
}
```

---

## 五、任务依赖（dependsOn）

### 5.1 单个依赖

```json
{
  "label": "运行",
  "type": "shell",
  "command": "./app",
  "dependsOn": "构建"
}
```

### 5.2 多个依赖（并行执行）

默认多个依赖会并行执行：

```json
{
  "label": "全部构建",
  "dependsOn": ["构建前端", "构建后端"],
  "dependsOrder": "parallel"
}
```

### 5.3 多个依赖（串行执行）

使用 `dependsOrder: "sequence"` 按数组顺序依次执行：

```json
{
  "label": "完整发布",
  "dependsOn": ["清理", "构建", "打包", "部署"],
  "dependsOrder": "sequence"
}
```

### 5.4 完整的依赖链示例

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "清理",
      "type": "shell",
      "command": "rm -rf build dist"
    },
    {
      "label": "安装依赖",
      "type": "shell",
      "command": "npm install",
      "dependsOn": "清理"
    },
    {
      "label": "构建",
      "type": "shell",
      "command": "npm run build",
      "dependsOn": "安装依赖",
      "group": "build"
    },
    {
      "label": "测试",
      "type": "shell",
      "command": "npm test",
      "dependsOn": "构建",
      "group": "test"
    },
    {
      "label": "打包",
      "type": "shell",
      "command": "tar -czf dist.tar.gz dist/",
      "dependsOn": "测试"
    }
  ]
}
```

执行「打包」任务时，会自动按顺序执行：清理 → 安装依赖 → 构建 → 测试 → 打包。

---

## 六、用户输入参数（inputs）

`inputs` 字段允许在任务运行前通过提示框获取用户输入，实现参数化任务。

### 6.1 输入类型

inputs 支持以下类型：

| 类型 | 说明 |
|------|------|
| `promptString` | 文本输入框 |
| `pickString` | 下拉选择框 |
| `command` | 执行 Neovim 命令获取输入值（overseer 扩展） |

---

### 6.2 promptString（文本输入）

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "创建文件",
      "type": "shell",
      "command": "touch ${input:filename}"
    }
  ],
  "inputs": [
    {
      "id": "filename",
      "type": "promptString",
      "description": "请输入文件名",
      "default": "newfile.txt",
      "password": false
    }
  ]
}
```

promptString 字段：
| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `id` | string | 是 | 唯一标识，在任务中通过 `${input:id}` 引用 |
| `type` | string | 是 | 必须为 `"promptString"` |
| `description` | string | 是 | 输入框提示文字 |
| `default` | string | 否 | 默认值 |
| `password` | boolean | 否 | 是否为密码输入（隐藏输入内容） |

---

### 6.3 pickString（下拉选择）

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "构建",
      "type": "shell",
      "command": "cmake --build build --config ${input:buildType}"
    }
  ],
  "inputs": [
    {
      "id": "buildType",
      "type": "pickString",
      "description": "选择构建类型",
      "options": ["Debug", "Release", "RelWithDebInfo", "MinSizeRel"],
      "default": "Debug"
    }
  ]
}
```

pickString 支持两种 options 写法：

**写法一：简单数组**
```json
"options": ["Debug", "Release"]
```

**写法二：带描述的对象数组**
```json
"options": [
  { "label": "调试版本", "value": "Debug" },
  { "label": "发布版本", "value": "Release" }
]
```

pickString 字段：
| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| `id` | string | 是 | 唯一标识 |
| `type` | string | 是 | 必须为 `"pickString"` |
| `description` | string | 是 | 选择框提示文字 |
| `options` | array | 是 | 选项列表 |
| `default` | string | 否 | 默认值，必须是 options 中的 value |

---

### 6.4 多个输入参数示例

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Git 提交",
      "type": "shell",
      "command": "git commit -m \"${input:commitMsg}\"",
      "dependsOn": ["Git 添加所有文件"]
    },
    {
      "label": "Git 添加所有文件",
      "type": "shell",
      "command": "git add ."
    },
    {
      "label": "Git 创建标签",
      "type": "shell",
      "command": "git tag -a v${input:version} -m \"${input:tagMsg}\""
    }
  ],
  "inputs": [
    {
      "id": "commitMsg",
      "type": "promptString",
      "description": "提交信息"
    },
    {
      "id": "version",
      "type": "promptString",
      "description": "版本号（如 1.0.0）"
    },
    {
      "id": "tagMsg",
      "type": "promptString",
      "description": "标签说明",
      "default": "Release version"
    }
  ]
}
```

---

## 七、问题匹配器（problemMatcher）

问题匹配器用于解析任务输出中的错误和警告，在 Neovim 中可以直接跳转到错误位置。

### 7.1 使用内置问题匹配器

```json
{
  "label": "gcc 编译",
  "type": "shell",
  "command": "gcc ${file} -o ${fileBasenameNoExtension}",
  "problemMatcher": ["$gcc"]
}
```

常用内置匹配器：
- `$gcc` - GCC/Clang 编译器错误
- `$go` - Go 编译器错误
- `$javac` - Java 编译器错误
- `$tsc` - TypeScript 编译器错误
- `$eslint` - ESLint 错误
- `$python` - Python 语法错误
- `$rustc` - Rust 编译器错误
- `$cmake` - CMake 错误

### 7.2 自定义问题匹配器

```json
{
  "label": "自定义编译",
  "type": "shell",
  "command": "mycompiler ${file}",
  "problemMatcher": {
    "owner": "mycompiler",
    "fileLocation": ["relative", "${workspaceFolder}"],
    "pattern": {
      "regexp": "^(.*):(\\d+):(\\d+):\\s+(warning|error):\\s+(.*)$",
      "file": 1,
      "line": 2,
      "column": 3,
      "severity": 4,
      "message": 5
    }
  }
}
```

pattern 字段说明：
| 字段 | 说明 |
|------|------|
| `regexp` | 匹配错误信息的正则表达式，使用捕获组 |
| `file` | 捕获组序号，对应文件路径 |
| `line` | 捕获组序号，对应行号 |
| `column` | 捕获组序号，对应列号 |
| `severity` | 捕获组序号，对应严重程度（error/warning/info） |
| `message` | 捕获组序号，对应错误信息 |
| `code` | 捕获组序号，对应错误代码（可选） |

fileLocation 说明：
- `"absolute"` - 文件路径是绝对路径
- `["relative", "${workspaceFolder}/subdir"]` - 文件路径是相对于指定目录的相对路径

---

## 八、多任务复合示例

以下是一个完整的 C++ 项目 tasks.json 示例，涵盖大部分功能：

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "清理构建目录",
      "type": "shell",
      "command": "rm -rf ${workspaceFolder}/build",
      "detail": "删除 build 目录"
    },
    {
      "label": "CMake 配置",
      "type": "shell",
      "command": "cmake",
      "args": [
        "-S",
        "${workspaceFolder}",
        "-B",
        "${workspaceFolder}/build",
        "-DCMAKE_BUILD_TYPE=${input:buildType}",
        "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON"
      ],
      "detail": "运行 CMake 配置",
      "dependsOn": ["清理构建目录"]
    },
    {
      "label": "CMake 构建",
      "type": "shell",
      "command": "cmake",
      "args": [
        "--build",
        "${workspaceFolder}/build",
        "-j${input:jobs}"
      ],
      "group": {
        "kind": "build",
        "isDefault": true
      },
      "detail": "构建项目",
      "dependsOn": ["CMake 配置"],
      "problemMatcher": ["$gcc"]
    },
    {
      "label": "运行程序",
      "type": "shell",
      "command": "${workspaceFolder}/build/${input:targetName}",
      "args": ["${input:runArgs}"],
      "detail": "运行编译后的程序",
      "dependsOn": ["CMake 构建"],
      "presentation": {
        "focus": true,
        "panel": "new"
      }
    },
    {
      "label": "运行测试",
      "type": "shell",
      "command": "ctest",
      "args": ["--output-on-failure"],
      "options": {
        "cwd": "${workspaceFolder}/build"
      },
      "group": "test",
      "detail": "运行单元测试",
      "dependsOn": ["CMake 构建"]
    },
    {
      "label": "完整流程",
      "dependsOn": ["清理构建目录", "CMake 配置", "CMake 构建", "运行测试"],
      "dependsOrder": "sequence",
      "detail": "清理→配置→构建→测试"
    }
  ],
  "inputs": [
    {
      "id": "buildType",
      "type": "pickString",
      "description": "选择构建类型",
      "options": [
        { "label": "调试（Debug）", "value": "Debug" },
        { "label": "发布（Release）", "value": "Release" },
        { "label": "带调试信息发布", "value": "RelWithDebInfo" }
      ],
      "default": "Debug"
    },
    {
      "id": "jobs",
      "type": "promptString",
      "description": "并行编译线程数",
      "default": "4"
    },
    {
      "id": "targetName",
      "type": "promptString",
      "description": "要运行的目标名称",
      "default": "main"
    },
    {
      "id": "runArgs",
      "type": "promptString",
      "description": "运行参数（可为空）",
      "default": ""
    }
  ]
}
```

---

## 九、overseer.nvim 扩展特性

除了标准 VSCode tasks.json 格式外，overseer.nvim 还支持一些扩展字段：

### 9.1 条件执行

```json
{
  "label": "仅在 Linux 运行",
  "type": "shell",
  "command": "lsb_release -a",
  "condition": "vim.fn.has('linux') == 1"
}
```

`condition` 字段为 Lua 表达式字符串，返回 true 时任务才可用。

### 9.2 任务优先级

```json
{
  "label": "高优先级任务",
  "type": "shell",
  "command": "echo high",
  "priority": 100
}
```

数值越大优先级越高，默认优先级为 50。

---

## 十、注意事项

1. **路径问题**：所有路径建议使用 `${workspaceFolder}` 等变量，不要硬编码绝对路径
2. **引号问题**：`args` 数组中的参数不需要额外加引号，即使参数包含空格
3. **Shell 特性**：只有 `type: "shell"` 才支持管道（`|`）、重定向（`>`/`<`）、`&&`/`||` 等 shell 语法
4. **依赖循环**：不要在 `dependsOn` 中形成循环依赖，会导致错误
5. **输入缓存**：同一个任务运行时，inputs 参数会被缓存，重跑任务时默认使用上次输入值

---

## 十一、常见问题

**Q：tasks.json 修改后不生效？**
A：在 Neovim 中执行 `:OverseerBuild` 命令重新加载任务即可。

**Q：如何在 overseer 中看到 tasks.json 定义的任务？**
A：执行 `:OverseerToggle` 打开任务面板，tasks.json 中的任务会显示在「VSCode tasks」分类下。

**Q：如何设置默认任务（类似 VSCode 的 Ctrl+Shift+B）？**
A：将任务的 `group` 设置为 `{ "kind": "build", "isDefault": true }`，然后通过 `:OverseerRun` 选择运行。
