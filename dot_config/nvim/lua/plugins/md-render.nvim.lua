return {
	"delphinus/md-render.nvim",
	version = "*",
	dependencies = {
		{ "nvim-tree/nvim-web-devicons", version = "*" }, -- optional: file type icons in code blocks
		{ "delphinus/budoux.lua", version = "*" }, -- optional: CJK phrase-level line breaking
	},
	cmd = "MdRender",
	init = function()
		-- 既定の 80 桁では表のセルが省略されやすいので広げる（ウィンドウがこれより狭ければ、その幅になる）
		vim.g.md_render_max_width = 120
	end,
	keys = {
		{ "<leader>mp", "<Plug>(md-render-preview)", desc = "Markdown preview (toggle)" },
		{ "<leader>mt", "<Plug>(md-render-preview-tab)", desc = "Markdown preview in tab (toggle)" },
		{ "<leader>ms", "<Plug>(md-render-split)", desc = "Markdown preview in split" },
		{ "<leader>mr", "<Plug>(md-render-toggle)", desc = "Markdown preview in place (toggle)" },
		{ "<leader>md", "<Plug>(md-render-demo)", desc = "Markdown render demo" },
	},
}
