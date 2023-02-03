local opt = vim.opt

opt.breakindent = true
opt.hidden = true
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.laststatus = 2
opt.mouse = ""
opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.splitright = true
opt.termguicolors = true
opt.undofile = true
opt.updatetime = 250
opt.cmdheight = 1
opt.scrolloff = 4
opt.swapfile = false

vim.cmd("colorscheme OceanicNext")

opt.path:remove("/usr/include")
opt.path:append("**")
opt.wildignorecase = true
opt.wildignore:append("**/node_modules/*")
opt.wildignore:append("**/.git/*")
