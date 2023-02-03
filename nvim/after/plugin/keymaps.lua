local g = vim.g
local keymap = vim.keymap.set

-- Space as leader key
keymap("", "<Space>", "<Nop>", { noremap = true, silent = true })
g.mapleader = " "

-- Tab to switch buffers
vim.keymap.set('n', '<Tab>', ':bn<cr>', {})
vim.keymap.set('n', '<S-Tab>', ':bN<cr>', {})

-- jk to exit insert mode
vim.keymap.set('i', 'jk', '<ESC>', {})

-- Move visual selection up and down
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- Up and Down keep cursor vertically centered
vim.keymap.set("n", "<C-d>", "<C-d>zz")
vim.keymap.set("n", "<C-u>", "<C-u>zz")

-- TODO: make full width quickfix open a function
-- Open quickfix window full width
vim.keymap.set("n", "<leader>qf", ":silent botright copen<CR>", { noremap = true, silent = true })

-- Search word under cursor, populate quickfix window and open it
vim.keymap.set("n", "<leader>*", ":vimgrep <c-r><c-w> %<CR>:silent botright copen<CR>", { noremap = true, silent = true })

-- Move through quickfix window items
vim.keymap.set("n", "<C-n>", ":cn<CR>")
vim.keymap.set("n", "<C-p>", ":cp<CR>")
vim.keymap.set("n", "<C-g>", ":cc")

-- Keeps previously yanked text when replacing a visual selection
vim.keymap.set("x", "<leader>p", [["_dP]])

-- Yank into system clipboard
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]])
vim.keymap.set("n", "<leader>Y", [["+Y]])

-- ctrl+h and ctrl+l to leader between vertical splits
vim.keymap.set('n', '<C-h>', '<C-w>h', {})
vim.keymap.set('n', '<C-l>', '<C-w>l', {})

-- mini.bufremove
vim.keymap.set('n', '<leader>w', ':lua MiniBufremove.delete()<cr>', {})

-- Prepopulate search and replace menu with word under cursor
vim.keymap.set("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

-- chmod+x current file
vim.keymap.set("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- Telescope
local builtin = require("telescope.builtin")
keymap('n', '<leader>ff', builtin.find_files, {})
keymap('n', '<leader>fg', builtin.live_grep, {})
keymap('n', '<leader>fb', builtin.buffers, {})
keymap('n', '<leader>fh', builtin.help_tags, {})
keymap('n', '<leader>fr', builtin.lsp_references, {})
keymap('n', '<leader>fs', builtin.git_status, {})

-- Zen Mode
keymap('n', '<leader>z', ":ZenMode<cr>")

-- NoNeckPain
keymap('n', '<leader>n', ":NoNeckPain<cr>")

-- Show Highlight group under cursor
keymap('n', '<leader>h', ':TSHighlightCapturesUnderCursor<CR>', {})
