return {
	"lewis6991/gitsigns.nvim",
	opts = {
		on_attach = function(bufnr)
			local gitsigns = require("gitsigns")

			local function map(mode, lhs, rhs, desc)
				vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
			end

			-- 差分表示（:diffthis など）の中では、組み込みの ]c / [c をそのまま使う
			local function nav(key, direction)
				return function()
					if vim.wo.diff then
						vim.cmd.normal({ vim.v.count1 .. key, bang = true })
					else
						gitsigns.nav_hunk(direction)
					end
				end
			end
			map("n", "]c", nav("]c", "next"), "Next hunk")
			map("n", "[c", nav("[c", "prev"), "Previous hunk")

			local function on_selection(action)
				return function()
					action({ vim.fn.line("."), vim.fn.line("v") })
				end
			end
			map("n", "<leader>gs", gitsigns.stage_hunk, "Stage / unstage hunk")
			map("n", "<leader>gr", gitsigns.reset_hunk, "Reset hunk")
			map("x", "<leader>gs", on_selection(gitsigns.stage_hunk), "Stage selected lines")
			map("x", "<leader>gr", on_selection(gitsigns.reset_hunk), "Reset selected lines")

			map("n", "<leader>gp", gitsigns.preview_hunk, "Preview hunk")
			map("n", "<leader>gd", gitsigns.diffthis, "Diff this file")
			map("n", "<leader>gb", function()
				gitsigns.blame_line({ full = true })
			end, "Blame line")
			map("n", "<leader>gB", gitsigns.toggle_current_line_blame, "Toggle inline blame")

			map({ "o", "x" }, "ih", gitsigns.select_hunk, "Select hunk")
		end,
	},
}
