local present, lspconfig = pcall(require, "lspconfig")

if not present then
	return
end
local util = lspconfig.util

local M = {}

M.on_attach = function(client, bufnr)
	client.server_capabilities.documentFormattingProvider = false
	client.server_capabilities.documentRangeFormattingProvider = false
end

M.capabilities = vim.lsp.protocol.make_client_capabilities()

M.capabilities.textDocument.completion.completionItem = {
	documentationFormat = { "markdown", "plaintext" },
	snippetSupport = true,
	preselectSupport = true,
	insertReplaceSupport = true,
	labelDetailsSupport = true,
	deprecatedSupport = true,
	commitCharactersSupport = true,
	tagSupport = { valueSet = { 1 } },
	resolveSupport = {
		properties = {
			"documentation",
			"detail",
			"additionalTextEdits",
		},
	},
}

-- 各种语言服务的配置：
-- vim.lsp.config有默认的配置，不需要修改配置的时候可以不写
-- vim.lsp.enable是否自动启用，打开文件时会根据文件类型自动启用
vim.lsp.config("lua_ls", {
	on_attach = M.on_attach,
	capabilities = M.capabilities,

	settings = {
		Lua = {
			runtime = {
				-- lua的版本
				version = "Lua 5.4",
				path = "/usr/share/nvim/runtime/lua",
			},
			diagnostics = {
				-- 识别vim为全局变量
				globals = { "vim" },
			},
			-- 运行环境
			workspace = {
				library = vim.api.nvim_get_runtime_file("", true),
			},
		},
	},
})
vim.lsp.enable("lua_ls")
vim.lsp.enable("clangd")
vim.lsp.enable("pylsp")
vim.lsp.enable("pyright")
-- vim.lsp.enable("jedi_language_server")
vim.lsp.config("jedi_language_server", {})
vim.lsp.enable("marksman")
vim.lsp.enable("lemminx")
vim.lsp.enable("groovyls")
vim.lsp.config("groovyls", {
	cmd = { "groovy-language-server" },
})
vim.lsp.enable("gradle_ls")
vim.lsp.enable("kotlin_language_server")
-- vim.lsp.enable("kotlin_lsp")
vim.lsp.enable("dockerls")
vim.lsp.enable("docker_compose_language_service")
vim.lsp.config("docker_compose_language_service", {
	cmd = { "docker-compose-langserver", "--stdio" },
	filetypes = { "yaml.docker-compose" },
	root_dir = util.root_pattern("docker-compose.yaml", "docker-compose.yml", "compose.yaml", "compose.yml"),
	single_file_support = true,
})
vim.lsp.enable("bashls")
vim.lsp.config("cmake", {
	on_attach = M.on_attach,
	capabilities = M.capabilities,
	cmd = { "cmake-language-server" },
	filetypes = { "cmake" },
	init_options = {
		buildDirectory = "build",
	},
	root_dir = util.root_pattern("CMakePresets.json", "CTestConfig.cmake", ".git", "build", "cmake"),
	single_file_support = true,
})
vim.lsp.enable("cmake")
vim.lsp.enable("awk_ls")
vim.lsp.enable("asm_ls")
vim.lsp.enable("html")
vim.lsp.enable("cssls")
vim.lsp.enable("yamlls")
vim.lsp.enable("ts_ls")
vim.lsp.enable("taplo")
vim.lsp.enable("dartls")
vim.lsp.enable("rust_analyzer")
vim.lsp.config("rust_analyzer", {
	cmd = { vim.fn.stdpath("data") .. "/mason/bin/rust-analyzer" },
})
vim.lsp.enable("rust_analyzer")
-- vue3
-- vim.lsp.config('volar', {
--   filetypes = {'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue', 'json'}
-- }
vim.lsp.enable("vuels")

local jsonls_capabilities = vim.lsp.protocol.make_client_capabilities()
jsonls_capabilities.textDocument.completion.completionItem.snippetSupport = true
vim.lsp.config("jsonls", {
	capabilities = jsonls_capabilities,
	cmd = { "vscode-json-language-server", "--stdio" },
	filetypes = { "json", "jsonc" },
	init_options = { provideFormatter = false },
	root_dir = vim.fn.getcwd(),
	single_file_support = true,
})
vim.lsp.enable("jsonls")
vim.lsp.enable("buf_ls")
vim.lsp.enable("mesonls")
-- vim.lsp.enable('vim_language_server')
vim.lsp.enable("sql_language_server")

-- jdtls
-- local jdtls_config = require("configs.lsp-jdtls").config
-- vim.lsp.config("jdtls", jdtls_config)
-- vim.lsp.enable("jdtls")

-- Neovim 0.12 移除了 :LspInfo/:LspLog 等内置命令，改为 :lsp 子命令
-- (:lsp enable/disable/stop/restart)。下面恢复这两个命令，方便查看 LSP 信息。
vim.api.nvim_create_user_command("LspLog", function()
	vim.cmd("tabnew " .. vim.lsp.log.get_filename())
end, { desc = "打开 LSP 日志文件" })

vim.api.nvim_create_user_command("LspInfo", function()
	local clients = vim.lsp.get_clients({ bufnr = 0 })
	if vim.tbl_isempty(clients) then
		clients = vim.lsp.get_clients()
	end
	local lines = { "LSP 客户端信息:" }
	for _, c in ipairs(clients) do
		lines[#lines + 1] = string.format("%s (id=%d)", c.name, c.id)
		lines[#lines + 1] = string.format("  root_dir: %s", c.config.root_dir or "-")
		local cmd = vim.tbl_get(c, "config", "cmd") or {}
		lines[#lines + 1] = string.format("  cmd: %s", table.concat(cmd, " "))
	end
	vim.cmd("enew")
	vim.bo.buftype = "nofile"
	vim.bo.bufhidden = "wipe"
	vim.bo.filetype = "text"
	vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end, { desc = "查看 LSP 客户端信息" })
