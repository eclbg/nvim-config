local keymap = vim.keymap.set

-- Space as leader key
-- Set in init.lua
-- keymap("", "<Space>", "<Nop>", { noremap = true, silent = true })
-- g.mapleader = " "

-- Explicitly keep <C-i> as <C-i>
keymap('n', '<C-i>', '<C-i>', {})

-- Tab to switch buffers
keymap('n', '<Tab>', ':bn<cr>', {})
keymap('n', '<S-Tab>', ':bN<cr>', {})

-- jk to exit insert or terminal mode
keymap('i', 'jk', '<ESC>', {})
keymap('t', 'jk', '<C-\\><C-n>', {})

-- alt+backspace to delete word in insert mode
keymap('i', '<Esc><BS>', '<C-w>')

-- Move visual selection up and down
keymap("v", "J", ":m '>+1<CR>gv=gv")
keymap("v", "K", ":m '<-2<CR>gv=gv")

-- n and N always jump to the next or previous search result, regardless of how the search was initiated
keymap("n", "n", "/<CR>", { desc = "n always jumps to the next search result" })
keymap("n", "N", "?<CR>", { desc = "N always jumps to the previous search result" })

-- C-E and C-Y also move cursor
-- keymap("n", "<C-e>", "<C-e>j")
-- keymap("n", "<C-y>", "<C-y>k")

-- Up and Down keep cursor vertically centered
-- keymap("n", "<C-d>", "<C-d>zz")
-- keymap("n", "<C-u>", "<C-u>zz")

-- TODO: make full width quickfix open a function
-- Open quickfix window full width
keymap("n", "<leader>qfo", ":silent botright copen<CR>", { noremap = true, silent = true })
keymap({ "n" }, "<leader>qfc", ":cclose<CR>", { noremap = true, silent = true })
keymap({ "n" }, "<leader>qfr", ":cexpr []<CR>", { noremap = true, silent = true })

-- Search word under cursor, populate quickfix window and open it
keymap("n", "<leader>*", ":vimgrep /\\<<c-r><c-w>\\>/ %<CR>:silent botright copen<CR>", { noremap = true, silent = true })

-- Close all windows without saving
keymap("n", "<leader>qqq", ":qa!<CR>", { noremap = true })

-- Move through quickfix window items
keymap("n", "<C-n>", ":cn<CR>")
keymap("n", "<C-p>", ":cp<CR>")

-- Keeps previously yanked text when replacing a visual selection
-- Not needed in recent versions of nvim. capital P does the same
-- keymap("x", "<leader>p", [["_dP]])

-- open netrw
keymap("n", "<leader>pv", ":Ex<CR>")

-- Yank into system clipboard
keymap({ "n", "v" }, "<leader>y", [["+y]])
keymap("n", "<leader>Y", [["+Y]])

-- Copy register to system clipboard
keymap("n", "<leader>cr", ":let @*=@", { desc = "Copy register to system clipboard -> :let @*=@" })

-- ctrl+h and ctrl+l to move between vertical splits
-- EDIT: Using Navigator for this now, as it integrates with tmux
-- keymap('n', '<C-h>', '<C-w>h', {})
-- keymap('n', '<C-l>', '<C-w>l', {})

-- mini.bufremove
vim.keymap.set('n', '<leader>w', ':lua MiniBufremove.delete()<cr>', {})

-- tmux-like zoom: <C-w>z opens current buffer in a dedicated zoom tab,
-- toggles off when pressed inside the zoom tab, and replaces the zoom tab
-- if pressed from another tab so tabs never accumulate.
-- Doesn't survive session save + restore
local zoom_tab = nil
local function toggle_zoom()
  local cur_tab = vim.api.nvim_get_current_tabpage()
  if zoom_tab and vim.api.nvim_tabpage_is_valid(zoom_tab) then
    if cur_tab == zoom_tab then
      vim.cmd('tabclose')
      zoom_tab = nil
      return
    end
    vim.api.nvim_set_current_tabpage(zoom_tab)
    vim.cmd('tabclose')
  end
  vim.cmd('tab split')
  zoom_tab = vim.api.nvim_get_current_tabpage()
end
keymap('n', '<C-w>z', toggle_zoom, { desc = 'Toggle tmux-like zoom (single tab)' })

-- Prepopulate search and replace menu with word under cursor
-- Deprecating as I'm not using it and will use the mapping for swapping treesitter objects
-- keymap("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]])

-- Clear search highlighted results
keymap("n", "<leader>/", ":noh<CR>", { silent = true })

-- chmod+x current file
keymap("n", "<leader>x", "<cmd>!chmod +x %<CR>", { silent = true })

-- Telescope
local builtin = require("telescope.builtin")
local extensions = require("telescope").extensions
keymap('n', '<leader>ff', function()
  builtin.find_files({
    previewer = {
      require("telescope.config").values.file_previewer({}),
      require("eclbg.telescope_outline").new(),
    },
  })
end, { desc = "Telescope: find_files" })
keymap('n', '<leader>fg', builtin.live_grep, { desc = "Telescope: live_grep" })
keymap('n', '<leader>fd', builtin.diagnostics, { desc = "Telescope: diagnostics" })
keymap('n', '<leader>fb', builtin.buffers, { desc = "Telescope: buffers" })
keymap('n', '<leader>fh', builtin.help_tags, { desc = "Telescope: help_tags" })
keymap('n', '<leader>flr', builtin.lsp_references, { desc = "Telescope: lsp_references" })
keymap('n', '<leader>fls', builtin.lsp_document_symbols, { desc = "Telescope: lsp_document_symbols" })
keymap('n', '<leader>fs', builtin.git_status, { desc = "Telescope: git_status" })
keymap('n', '<leader>fm', builtin.keymaps, { desc = "Telescope: keymaps" })
keymap('n', '<leader>fr', builtin.resume, { desc = "Telescope: resume" })
keymap('n', '<leader>fa', extensions.aerial.aerial, { desc = "Telescope: extensions.aerial" })

-- UndoTree
-- keymap('n', '<leader>u', vim.cmd.UndotreeToggle, {})

-- Toggle Fugitive window
keymap('n', '<leader>g', vim.cmd.Git, {})

-- NoNeckPain
keymap('n', '<leader>n', ":NoNeckPain<cr>")

-- ZenMode
keymap('n', '<leader>z', ":ZenMode<cr>")

-- nvim-treesitter-context
keymap('n', '<leader>ct', ":TSContextToggle<cr>")

-- nvim-tree
keymap('n', '<leader>tt', ":NvimTreeToggle<CR>")
keymap('n', '<leader>T', ":NvimTreeFindFile<CR>")

-- Custom utils
keymap('n', '<leader>ty', ":CopyPythonTestPath<CR>", { desc = 'Copy Python test path' })
keymap('n', '<leader>tvy', ":CopyPythonTestPath verbose<CR>", { desc = 'Copy Python test path (verbose)' })

-- Yank a local link (full path and line, or line range in visual mode) to the clipboard
local function yank_local_link()
  local path = vim.fn.expand("%:p")
  local link
  if vim.fn.mode():match("[vV\22]") then
    local s, e = vim.fn.line("v"), vim.fn.line(".")
    if s > e then s, e = e, s end
    link = s == e and ("%s:%d"):format(path, s) or ("%s:%d-%d"):format(path, s, e)
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
  else
    link = ("%s:%d"):format(path, vim.fn.line("."))
  end
  vim.fn.setreg("+", link)
  vim.notify(link)
end
keymap({ "n", "v" }, "<leader>lly", yank_local_link, { desc = "Yank local link to current line(s)" })
