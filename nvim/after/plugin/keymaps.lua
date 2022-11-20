local g = vim.g
local api = vim.api
local keymap = vim.keymap.set

-- Space as leader key
keymap("", "<Space>", "<Nop>", { noremap = true, silent = true })
g.mapleader = " "

-- Tab to switch buffers
vim.keymap.set('n', '<Tab>', ':bn<cr>', {})
vim.keymap.set('n', '<S-Tab>', ':bN<cr>', {})

-- ctrl+h and ctrl+l to move between vertical splits
vim.keymap.set('n', '<C-h>', '<C-w>h', {})
vim.keymap.set('n', '<C-l>', '<C-w>l', {})

-- mini.bufremove
vim.keymap.set('n', '<leader>w', ':lua MiniBufremove.delete()<cr>', {})

-- Telescope
local builtin = require("telescope.builtin")
keymap('n', '<leader>ff', builtin.find_files, {})
keymap('n', '<leader>fg', builtin.live_grep, {})
keymap('n', '<leader>fb', builtin.buffers, {})
keymap('n', '<leader>fh', builtin.help_tags, {})

-- Zen Mode
keymap('n', '<leader>z', ":ZenMode<cr>")
