return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "modern",
		triggers = {
			{ "<auto>", mode = "nxso" },
			-- s は Vim の組み込みコマンドなので、自動では候補が出ない
			{ "s", mode = "n" },
		},
		spec = {
			-- ; は組み込みの「f / t の繰り返し」として表示されるので、名前を付け直す
			{ "<leader>", group = "Leader", mode = { "n", "v" } },
			{ "s", group = "Window", mode = "n" },
			{
				mode = { "n", "v" },
				{
					"<leader>c",
					group = "Claude Code",
					icon = { icon = "󰛄" },
				},
				{ "<leader>d", group = "Duck" },
				{ "<leader>g", group = "Git" },
				{ "<leader>l", group = "LSP" },
				{ "<leader>m", group = "Markdown" },
				{
					"<leader>f",
					group = "Finder",
					icon = { icon = "" },
				},
				{
					"<leader>?",
					function()
						require("which-key").show({ global = false })
					end,
					desc = "Keymaps in this buffer",
				},
			},
		},
	},
}
