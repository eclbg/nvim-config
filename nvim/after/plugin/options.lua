local opt = vim.opt

opt.autoindent = true
opt.breakindent = true
opt.hidden = true
opt.ignorecase = true
opt.smartcase = true
opt.laststatus = 2
opt.mouse = ""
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
  - "t" -- Don't auto format my code. I got linters for that.
  + "c" -- In general, I like it when comments respect textwidth
  + "q" -- Allow formatting comments w/ gq
  - "o" -- O and o, don't continue comments
  + "r" -- But do continue when pressing enter.
  + "n" -- Indent past the formatlistpat, not underneath it.
  + "j" -- Auto-remove comments if possible.
  - "2" -- I'm not in gradeschool anymore


vim.cmd("colorscheme OceanicNext")

opt.path:remove("/usr/include")
opt.path:append("**")
opt.wildignorecase = true
opt.wildignore:append("**/node_modules/*")
opt.wildignore:append("**/.git/*")
