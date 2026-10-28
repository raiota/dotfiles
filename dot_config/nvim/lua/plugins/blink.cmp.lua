-- カーソルが Markdown のリンク先（`](...` や `[[...`）の中にあれば、そこまでに入力した文字列を返す
local function markdown_link_target(ctx)
	if vim.bo[ctx.bufnr].filetype ~= "markdown" then
		return nil
	end
	local before = ctx.line:sub(1, ctx.cursor[2])
	return before:match("%]%(([^)]*)$") or before:match("%[%[([^%]]*)$")
end

-- ルート基準のパス abs（/docs/a.md）を、ルートからの相対ディレクトリ dir から見た相対パスにする
local function relative_from(dir, abs)
	local from = dir == "." and {} or vim.split(dir, "/")
	local to = vim.split(abs:sub(2), "/")
	-- marksman はパスを URL エンコードして返すので、デコードしてから比べる
	local i = 1
	while i < #to and from[i] == vim.uri_decode(to[i]) do
		i = i + 1
	end
	local parts = {}
	for _ = i, #from do
		table.insert(parts, "..")
	end
	return table.concat(vim.list_extend(parts, to, i), "/")
end

-- marksman はリンク先をリポジトリルート基準のパスで補完するので、編集中のファイルからの相対パスに直す
local function marksman_paths_to_relative(ctx, items)
	local buf_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(ctx.bufnr))
	for _, item in ipairs(items) do
		local client = item.client_name == "marksman" and vim.lsp.get_client_by_id(item.client_id)
		local dir = client and client.root_dir and vim.fs.relpath(client.root_dir, buf_dir)
		local edit = item.textEdit
		if dir and edit then
			-- newText は `/docs/a.md` だけのこともあれば、`[text](/docs/a.md#anchor)` のようにリンク全体のこともある
			local head, abs, tail = edit.newText:match("^(.-%]%()(/[^)#]*)(.*)$")
			if not abs then
				head, abs, tail = "", edit.newText:match("^(/[^)#]*)(.*)$")
			end
			if abs then
				edit.newText = head .. relative_from(dir, abs) .. tail
				if item.filterText then
					item.filterText = edit.newText
				end
			end
		end
	end
	return items
end

return {
	"saghen/blink.cmp",
	dependencies = {
		"fang2hou/blink-copilot",
	},
	version = "*",
	event = { "InsertEnter", "CmdLineEnter" },
	init = function()
		-- autopairs が `(` や `[` の後ろに閉じ括弧を入れるため、blink.cmp は直前の文字をトリガー文字と認識できない。
		-- そこで Markdown のリンク先を書き始めたら、自分で補完を開く
		vim.api.nvim_create_autocmd("TextChangedI", {
			group = vim.api.nvim_create_augroup("plugins/blink.cmp.lua", {}),
			callback = function(args)
				if vim.bo[args.buf].filetype ~= "markdown" then
					return
				end
				local before = vim.api.nvim_get_current_line():sub(1, vim.api.nvim_win_get_cursor(0)[2])
				if before:match("%]%($") or before:match("%[%[$") then
					-- blink.cmp 自身の TextChangedI は閉じ括弧を見てメニューを閉じるので、その後に開く
					vim.schedule(function()
						require("blink.cmp").show()
					end)
				end
			end,
		})
	end,
	opts = {
		keymap = {
			preset = "default",
		},
		appearance = {
			nerd_font_variant = "mono",
		},
		completion = {
			menu = {
				border = "single",
			},
			documentation = {
				auto_show = true,
				window = {
					border = "single",
				},
			},
		},
		signature = {
			window = {
				border = "single",
			},
		},
		sources = {
			default = { "snippets", "lsp", "path", "buffer", "copilot" },
			per_filetype = {
				markdown = { "snippets", "lsp", "path" },
			},
			providers = {
				lsp = {
					transform_items = marksman_paths_to_relative,
				},
				path = {
					-- 見出しアンカー（`#` 以降）の入力中はファイルを候補に出さない
					should_show_items = function(ctx)
						local target = markdown_link_target(ctx)
						return not (target and target:find("#"))
					end,
				},
				snippets = {
					should_show_items = function(ctx)
						return markdown_link_target(ctx) == nil
					end,
				},
				copilot = {
					name = "copilot",
					module = "blink-copilot",
					score_offset = 100,
					async = true,
				},
			},
		},
		snippets = { preset = "luasnip" },
	},
	opts_extend = { "sources.default" },
}
