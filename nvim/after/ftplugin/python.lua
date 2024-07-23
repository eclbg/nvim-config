vim.bo.shiftwidth = 4
vim.bo.tabstop = 4
vim.bo.softtabstop = 2
vim.bo.textwidth = 120 -- Only used for breaking comments automatically
vim.bo.expandtab = true
vim.bo.autoindent = true
vim.opt.relativenumber = true

vim.keymap.set('n', '<leader>D', 'Oimport pdb; pdb.set_trace()  # fmt: skip<ESC>', {})
