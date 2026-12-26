-- Rex — セッションが残り続けるターミナル（macOS のアプリ）
-- 今の herdr（~/.config/herdr/config.toml）と同じキーで操作できるようにする。
-- 確認は `rex config check`、反映は `rex config reload`（prefix+shift+r）、読み込まれたキーの一覧は `rex keymap`。
--
-- 用語の対応: herdr の workspace = Rex の session、タブ = window（tab）、ペイン = block（pane）
-- 記号のキーは shift を押す前の文字で書く。US 配列なら | は shift+\、& は shift+7

local PREFIX = "ctrl+a"

local function bind(key, action, args)
  rex.bind(PREFIX .. ">" .. key, action, args)
end

-- 2 回押すと素の Ctrl+A がペインに届く
bind("ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- ==========================
-- タブ
-- ==========================

bind("c", "client.tab.new")
bind("n", "client.tab.next")
bind("p", "client.tab.previous")
for i = 1, 9 do
  bind(tostring(i), "client.tab.goto", { index = i })
end
bind("shift+t", "client.tab.rename")
bind("shift+x", "client.tab.close")
bind("shift+7", "client.tab.close") -- &

-- ==========================
-- ペイン
-- ==========================

bind("v", "pane.split", { direction = "right" })
bind("shift+\\", "pane.split", { direction = "right" }) -- |
bind("-", "pane.split", { direction = "down" })

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  bind(key, "pane.focus", { direction = direction })
  bind("shift+" .. key, "pane.move", { direction = direction })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
end
bind("tab", "pane.focus_next")
bind("shift+tab", "pane.focus_previous")
bind("z", "pane.zoom")
bind("x", "pane.close")
bind("shift+p", "pane.rename")
bind("[", "pane.copy_mode.enter")

-- prefix+r のあとは、h/j/k/l か矢印キーを続けて押して大きさを変える。Escape か Enter で抜ける
rex.mode("resize", { exclusive = true })
bind("r", "client.mode.enter", { name = "resize" })
for _, direction in ipairs({ "left", "down", "up", "right" }) do
  rex.bind("resize/" .. direction, "pane.resize", { direction = direction })
end
rex.bind("resize/=", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")

-- ==========================
-- セッション（herdr の workspace）
-- ==========================

bind("w", "session.switch")
bind("g", "pane.go_to")
bind("shift+n", "session.new")
bind("shift+w", "session.rename")
bind("shift+d", "session.close")

-- ==========================
-- アプリ
-- ==========================

bind("b", "client.sidebar.toggle")
bind("o", "client.sidebar.activity.toggle") -- 対応が要るエージェントの一覧
bind("q", "client.visibility.toggle") -- detach の代わりにアプリを隠す。セッションは動き続ける
bind("s", "client.settings")
bind("shift+r", "client.config.reload")
bind("shift+/", "client.palette.toggle") -- ?。すべての操作とそのキーを検索できる

-- ==========================
-- 再起動後の再開
-- ==========================

-- Claude Code を自動で再開するのは、ghq で管理するリポジトリの中だけにする。
-- 一時フォルダなどで動かしていたものはシェルに戻るので、続けるときは `claude --resume` を使う
rex.set("resume.trust.claude.dir", "~/repos")

-- ==========================
-- 自作のアクション（コマンドパレットからも呼べる）
-- ==========================

local SHELL = "com.superlogical.terminal.shell"
local TERMINAL = "com.superlogical.terminal"

-- Rex のサーバーは launchd から起動し、Homebrew の PATH も XDG_CONFIG_HOME も持たない。
-- コマンドは、それらを設定する fish（config.fish）を通して動かす
local FISH = "/opt/homebrew/bin/fish"

-- API は失敗すると nil とメッセージを返すので、エラーにして画面に出す
local function must(result, err)
  if result == nil then
    error(err or "unknown error", 0)
  end
  return result
end

-- フォーカスしているペインの前面で動いているプロセスの場所。`chezmoi cd` などでサブシェルに入っていても、見ている場所になる
local function current_dir(ctx)
  local process = rex.block.call(TERMINAL, "process", { block_id = ctx.block_id })
  local foreground = process and process.foreground
  return foreground and foreground.cwd or os.getenv("HOME")
end

local function popup(ctx, command)
  must(rex.session.new_layer({
    bounds = { 0.05, 0.05, 0.9, 0.9 },
    focus = true,
    layout = rex.layout.block({
      flavor = SHELL,
      options = { cwd = current_dir(ctx), command = { FISH, "-c", command } },
    }),
  }))
end

rex.action({
  name = "popup_lazygit",
  title = "Open lazygit",
  category = "dotfiles",
  run = function(ctx)
    popup(ctx, "lazygit")
  end,
})
bind("alt+g", "popup_lazygit")

-- main から今の作業ツリーまでの変更をまとめて読む。hunk がエラーで終わったときは、メッセージを読めるように Enter まで閉じない
rex.action({
  name = "popup_hunk",
  title = "Open hunk diff main",
  category = "dotfiles",
  run = function(ctx)
    popup(ctx, "hunk diff main; or read -P 'Press Enter to close '")
  end,
})
bind("alt+d", "popup_hunk")

-- fish でコマンドを動かし、標準出力を返す。引数は fish の $argv として渡す
local function run(command, ...)
  local result = must(rex.exec({ FISH, "-c", command, ... }))
  if not result.ok then
    error(result.stderr ~= "" and result.stderr or command .. " failed", 0)
  end
  return result.stdout
end

-- ghq のリポジトリを選び、同じ名前のセッションがあれば移動し、なければ作る（herdr の hw と同じ）
rex.action({
  name = "open_repository",
  title = "Open Repository…",
  category = "dotfiles",
  run = function()
    local items = {}
    for path in run("ghq list --full-path"):gmatch("[^\n]+") do
      table.insert(items, { id = path, title = path:match("[^/]+$"), subtitle = path })
    end

    local path, reason = rex.ui.pick({ title = "Open Repository", items = items })
    if path == nil then
      if reason ~= "cancelled" then
        error("could not ask for a repository: " .. tostring(reason), 0)
      end
      return
    end

    local name = path:match("[^/]+$")
    local id
    for _, session in ipairs(rex.json.decode(run("rex ls --json")).sessions) do
      if session.label == name then
        id = session.session_id
        break
      end
    end
    id = id or rex.json.decode(run("rex new $argv[1] --cwd $argv[2] --json", name, path)).session_id
    rex.client.queue("session.select", { session_id = id })
  end,
})
bind("f", "open_repository")

-- 左に Neovim、右に Claude Code、下にシェルのタブを開く（herdr の hdl と同じ比率）。
-- コマンドはシェルに打ち込むので、終了してもペインは残る
rex.action({
  name = "dev_layout",
  title = "Open Dev Layout",
  category = "dotfiles",
  run = function(ctx)
    local dir = current_dir(ctx)
    local function shell(input)
      return rex.layout.block({ flavor = SHELL, options = { cwd = dir, initial_input = input } })
    end
    must(rex.session.new_window({
      window_label = dir:match("[^/]+$"),
      layout = rex.layout.vertical(0.85, rex.layout.horizontal(0.7, shell("nvim .\n"), shell("claude\n")), shell()),
    }))
  end,
})

-- 見た目や通知はこのファイルに直接は書けず、アプリの側に保存される。
-- そこで、Ghostty と herdr に揃えた値をまとめて入れるアクションにしておき、端末ごとに一度だけ
-- コマンドパレット（Cmd+Shift+P）から「Apply Dotfiles Settings」を実行する
local settings = {
  { "interface.appearance.scheme", "dark" },
  { "terminal.typography.font", "UDEV Gothic NF" },
  { "terminal.typography.size", 12 },
  { "terminal.advanced_fonts.ligatures", false },
  { "interface.pane_padding.horizontal", 4 },
  { "interface.pane_padding.vertical", 4 },
  -- 左 Option を Alt として送る（Claude Code の Option を使うショートカットのため）
  { "terminal.keyboard.option", "left_sends_alt" },
  -- prefix を押したあと、続けて押せるキーを出す
  { "terminal.keyboard.sequence_hints", true },
  { "notifications.activity.system_notifications", true },
}

rex.action({
  name = "apply_dotfiles_settings",
  title = "Apply Dotfiles Settings",
  category = "dotfiles",
  run = function()
    for _, setting in ipairs(settings) do
      rex.client.queue("client.setting." .. setting[1], { value = setting[2] })
    end
    -- Catppuccin は内蔵されていないので、ファイルから取り込んで選ぶ
    rex.client.queue("client.theme.import", { path = os.getenv("HOME") .. "/.config/rex/themes/catppuccin-macchiato" })
  end,
})
