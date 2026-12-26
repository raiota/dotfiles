return {
	"ibhagwan/fzf-lua",
	event = "UIEnter",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	opts = {},
	keys = {
		{
			"<leader>ff",
			"<cmd>FzfLua files<cr>",
			desc = "Find files",
			mode = "n",
		},
		{
			"<leader>fg",
			"<cmd>FzfLua live_grep<cr>",
			desc = "Live grep",
			mode = "n",
		},
		{
			"<leader>fb",
			"<cmd>FzfLua buffers<cr>",
			desc = "Buffers",
			mode = "n",
		},
		{
			"<leader>fo",
			"<cmd>FzfLua oldfiles<cr>",
			desc = "Recent files",
			mode = "n",
		},
		{
			"<leader>fr",
			"<cmd>FzfLua resume<cr>",
			desc = "Resume last search",
			mode = "n",
		},
		{
			"<leader>fd",
			"<cmd>FzfLua diagnostics_document<cr>",
			desc = "Diagnostics (buffer)",
			mode = "n",
		},
		{
			"<leader>fs",
			"<cmd>FzfLua lsp_document_symbols<cr>",
			desc = "Symbols (buffer)",
			mode = "n",
		},
		{
			"<leader>fS",
			"<cmd>FzfLua lsp_live_workspace_symbols<cr>",
			desc = "Symbols (workspace)",
			mode = "n",
		},
		{
			"<leader>fc",
			"<cmd>FzfLua git_status<cr>",
			desc = "Changed files (git)",
			mode = "n",
		},
		{
			"<leader>fk",
			"<cmd>FzfLua keymaps<cr>",
			desc = "Search keymaps",
			mode = "n",
		},
	},
}
