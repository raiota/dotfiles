-- 編集中のバッファに装飾を重ねる。画像や図を含む文書をじっくり読むときは md-render.nvim（<leader>m）を使う
return {
	"MeanderingProgrammer/render-markdown.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	ft = "markdown",
	---@module 'render-markdown'
	---@type render.md.UserConfig
	opts = {
		-- 見出しやコードブロックの印で、git や診断の印が隠れないようにする
		sign = { enabled = false },
	},
	keys = {
		{ "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", desc = "Markdown decoration (toggle)" },
	},
}
