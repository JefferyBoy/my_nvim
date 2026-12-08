local config = {
	"epwalsh/obsidian.nvim",
	version = "*",
	lazy = true,
	ft = "markdown",
	dependencies = {
		"nvim-lua/plenary.nvim",
	},
	opts = {
		workspaces = {
			{
				name = "personal",
				path = "/media/mxlei/data/notebook",
			},
		},
	},
	config = function(_, opts)
		-- Obsidian 的额外语法（如 [[链接]]、标注）需要 conceallevel 为 1 或 2
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "markdown",
			callback = function()
				vim.wo.conceallevel = 2
			end,
		})
		require("obsidian").setup(opts)
	end,
}
return config
