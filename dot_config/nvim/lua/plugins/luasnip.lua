return {
	"L3MON4D3/LuaSnip",
	event = "InsertEnter",
	version = "v2.*",
	dependencies = {
		"rafamadriz/friendly-snippets",
	},
	-- スニペット内の移動は blink.cmp の <Tab> / <S-Tab> で行う
	config = function()
		require("luasnip.loaders.from_vscode").lazy_load()
	end,
}
