vim.bo.textwidth = 100 -- Will only affect comments as long as formatoptions has -t and +c
vim.bo.autoindent = true
vim.opt_local.formatoptions = vim.opt_local.formatoptions + "t"
