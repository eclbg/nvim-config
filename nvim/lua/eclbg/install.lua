-- Lazy can rewrite its lockfile while installing missing plugins at startup.
-- Always reload the working-tree pins before restoring existing plugins.
local ok, err = pcall(function()
  local manager = require("lazy.manage")
  local config = require("lazy.core.config")
  local lock = require("lazy.manage.lock")
  local upgrade = vim.env.NVIM_INSTALL_UPGRADE == "1"
  local pins = vim.json.decode(table.concat(vim.fn.readfile(vim.env.NVIM_INSTALL_LOCKFILE), "\n"))

  local function check_errors()
    for name, plugin in pairs(config.plugins) do
      for _, task in ipairs(plugin._.tasks or {}) do
        assert(not task:has_errors(), "Failed to install " .. name)
      end
    end
  end

  lock.lock = vim.deepcopy(pins)
  lock._loaded = true
  manager.install({ wait = true, lockfile = not upgrade })
  check_errors()

  if upgrade then
    manager.update({ wait = true })
  else
    lock.lock = vim.deepcopy(pins)
    manager.restore({ wait = true })
  end
  check_errors()

  if not upgrade then
    local git = require("lazy.manage.git")
    for name, pin in pairs(pins) do
      local plugin = config.plugins[name]
      if plugin and not plugin._.is_local then
        local info = git.info(plugin.dir)
        assert(info and info.commit == pin.commit, "Locked commit was not installed for " .. name)
      end
    end
  end
end)

if not ok then
  vim.api.nvim_err_writeln(tostring(err))
  vim.cmd("cquit 1")
end
