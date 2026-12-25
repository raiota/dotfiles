return {
	"folke/which-key.nvim",
	event = "VeryLazy",
	opts = {
		preset = "modern",
		spec = {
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
					desc = "Buffer Local Keymaps (which-key)",
				},
			},
		},
	},
}
