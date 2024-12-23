local opt = vim.opt

opt.autoindent = true
opt.breakindent = true
opt.hidden = true
opt.ignorecase = true
opt.smartcase = true
opt.laststatus = 2
-- opt.wrapscan = false
opt.mouse = "a"
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.splitright = true
opt.termguicolors = true
opt.undofile = true
opt.updatetime = 1000
opt.cmdheight = 1
opt.scrolloff = 8
opt.swapfile = false

opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
opt.expandtab = true

opt.formatoptions = opt.formatoptions
  - "a" -- Auto formatting is BAD.
  - "t" -- Don't auto wrap my code. I got linters for that.
  + "c" -- But do autowrap comments to respect textwidth (if set in ftplugin)
  + "q" -- Allow formatting comments w/ gq
  - "o" -- O and o, don't continue comments
  + "r" -- But do continue comments when pressing enter.
  + "n" -- Indent past the formatlistpat, not underneath it. For nice numbered lists.
  + "j" -- Auto-remove comment prefix if possible when joining rows with J
  - "2" -- I'm not in gradeschool anymore. Indents first line further than the rest. Ew


vim.cmd("colorscheme github_light")

opt.path:remove("/usr/include")
opt.path:append("**")
opt.wildignorecase = true
opt.wildignore:append("**/node_modules/*")
opt.wildignore:append("**/.git/*")
