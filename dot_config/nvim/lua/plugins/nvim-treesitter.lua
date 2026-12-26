local parsers = {
	"bash",
	"css",
	"diff",
	"dockerfile",
	"fish",
	"git_config",
	"gitcommit",
	"go",
	"gomod",
	"gosum",
	"haskell",
	"html",
	"javascript",
	"json",
	"lua",
	"make",
	"markdown",
	"markdown_inline",
	"mermaid",
	"python",
	"query",
	"regex",
	"sql",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"yaml",
}

return {
	"nvim-treesitter/nvim-treesitter",
	build = ":TSUpdate",
	lazy = false,
	config = function()
		require("nvim-treesitter").setup({})
		-- 導入済みなら何もしない。初回は裏で入るので、開いていたファイルは :e で開き直すと色が付く
		if vim.fn.executable("tree-sitter") == 1 then
			require("nvim-treesitter").install(parsers)
		else
			vim.notify("tree-sitter-cli is missing: parsers are not installed", vim.log.levels.WARN)
		end
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				if pcall(vim.treesitter.start, ev.buf) then
					vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}
