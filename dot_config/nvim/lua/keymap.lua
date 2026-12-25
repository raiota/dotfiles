-- Redo:
vim.keymap.set("n", "U", "<C-r>", { desc = "Redo" })

-- Move 10 lines:
vim.keymap.set("n", "K", "10<Up>", { desc = "Up 10 lines" })
vim.keymap.set("n", "J", "10<Down>", { desc = "Down 10 lines" })

-- Separate Window:
vim.keymap.set("n", "ss", "<C-w>s", { desc = "Split below" })
vim.keymap.set("n", "sv", "<C-w>v", { desc = "Split right" })

-- Move Window:
vim.keymap.set("n", "sj", "<C-w>j", { desc = "Go to window below" })
vim.keymap.set("n", "sk", "<C-w>k", { desc = "Go to window above" })
vim.keymap.set("n", "sl", "<C-w>l", { desc = "Go to right window" })
vim.keymap.set("n", "sh", "<C-w>h", { desc = "Go to left window" })

vim.keymap.set("n", "j", "gj", { desc = "Down (display line)" })
vim.keymap.set("n", "k", "gk", { desc = "Up (display line)" })

-- Leader
vim.g.mapleader = ";"
