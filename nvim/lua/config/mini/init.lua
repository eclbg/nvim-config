-- default settings
require("mini.comment").setup({})
require("mini.tabline").setup({})
require("mini.indentscope").setup({
  draw = { delay = 50 }
})
require("mini.cursorword").setup({})
require("mini.sessions").setup({})
require("mini.bufremove").setup({})
-- require("mini.completion").setup({})

-- custom settings
require("config.mini.base16")
