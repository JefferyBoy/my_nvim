local present, nvimtree = pcall(require, "nvim-tree")

if not present then
	return
end

local function copy_uri_to_clipboard()
	local utils = require("nvim-tree.utils")

	local nodes = utils.is_visual_mode() and utils.get_visual_nodes()
	if not nodes or #nodes == 0 then
		local explorer = require("nvim-tree.core").get_explorer()
		local node = explorer and explorer:get_node_at_cursor()
		nodes = node and { node } or {}
	end

	nodes = vim.tbl_filter(function(n)
		return n.name ~= ".."
	end, nodes)
	nodes = utils.filter_descendant_nodes(nodes)

	if #nodes == 0 then
		return
	end

	local uris = {}
	for _, n in ipairs(nodes) do
		table.insert(uris, vim.uri_from_fname(n.absolute_path))
	end
	local content = table.concat(uris, "\r\n") .. "\r\n"

	local cmd
	if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 then
		cmd = "wl-copy --type text/uri-list"
	elseif vim.fn.executable("xclip") == 1 then
		cmd = "xclip -selection clipboard -t text/uri-list"
	else
		vim.notify("需要 wl-copy 或 xclip 才能复制文件 URI", vim.log.levels.WARN)
		return
	end

	local job_id = vim.fn.jobstart(cmd, vim.empty_dict())
	if job_id <= 0 then
		vim.notify("无法启动剪贴板工具: " .. cmd, vim.log.levels.ERROR)
		return
	end
	vim.fn.chansend(job_id, content)
	vim.fn.chanclose(job_id, "stdin")

	vim.notify(string.format("已复制 %d 个文件 URI 到系统剪贴板", #uris), vim.log.levels.INFO)
end

local options = {
	filters = {
		dotfiles = false,
	},
	disable_netrw = true,
	hijack_netrw = true,
	hijack_cursor = true,
	hijack_unnamed_buffer_when_opening = false,
	update_cwd = true,
	update_focused_file = {
		enable = true,
		update_cwd = false,
	},
	view = {
		adaptive_size = true,
		side = "left",
		width = 25,
	},
	git = {
		enable = false,
		ignore = true,
	},
	filesystem_watchers = {
		enable = true,
	},
	actions = {
		use_system_clipboard = true,
		open_file = {
			resize_window = false,
		},
	},
	on_attach = function(bufnr)
		local api = require("nvim-tree.api")

		local function opts(desc)
			return { desc = "nvim-tree: " .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
		end

		api.map.on_attach.default(bufnr)
		vim.keymap.set({ "n", "x" }, "gu", copy_uri_to_clipboard, opts("Copy URI to system clipboard"))
	end,
	renderer = {
		highlight_git = false,
		highlight_opened_files = "none",
		root_folder_label = false,

		indent_markers = {
			enable = false,
		},

		icons = {
			show = {
				file = true,
				folder = true,
				folder_arrow = true,
				git = false,
			},

			glyphs = {
				default = "",
				symlink = "",
				folder = {
					default = "",
					empty = "",
					empty_open = "",
					open = "",
					symlink = "",
					symlink_open = "",
					arrow_open = "",
					arrow_closed = "",
				},
				git = {
					unstaged = "✗",
					staged = "✓",
					unmerged = "",
					renamed = "➜",
					untracked = "★",
					deleted = "",
					ignored = "◌",
				},
			},
		},
	},
}

vim.g.nvimtree_side = options.view.side

nvimtree.setup(options)
