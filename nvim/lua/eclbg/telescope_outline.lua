local M = {}

local ns = vim.api.nvim_create_namespace("eclbg.telescope_outline")

-- Parse a file in a hidden buffer with aerial's treesitter backend and return outline lines.
local function outline(path)
  local ok, contents = pcall(vim.fn.readfile, path)
  if not ok then
    return { "Could not read " .. path }, {}
  end
  local ft = vim.filetype.match({ filename = path, contents = contents })
  if not ft then
    return { "No filetype detected" }, {}
  end

  local aerial_config = require("aerial.config")
  local data = require("aerial.data")
  local highlight = require("aerial.highlight")
  local treesitter = require("aerial.backends.treesitter")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, contents)
  -- Skip FileType autocmds so LSP clients and aerial do not attach to this throwaway buffer.
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("noautocmd setlocal filetype=" .. ft)
  end)

  local lines, highlights = {}, {}
  local supported, msg = treesitter.is_supported(buf)
  if supported then
    treesitter.fetch_symbols_sync(buf)
    local bufdata = data.get(buf)
    for _, item in ipairs(bufdata and bufdata.flat_items or {}) do
      local indent = string.rep("  ", item.level)
      local icon = aerial_config.get_icon(buf, item.kind)
      table.insert(lines, ("%s%s %s"):format(indent, icon, item.name))
      table.insert(highlights, {
        { #indent, #indent + #icon, highlight.get_highlight(item, true, false) },
        { #indent + #icon + 1, -1, highlight.get_highlight(item, false, false) },
      })
    end
    if #lines == 0 then
      lines = { "No symbols found" }
    end
  else
    lines = { msg }
  end

  data.delete_buf(buf)
  vim.api.nvim_buf_delete(buf, { force = true })
  return lines, highlights
end

function M.new()
  local from_entry = require("telescope.from_entry")
  return require("telescope.previewers").new_buffer_previewer({
    title = "Outline",
    -- Cache outlines per file, separately from the file previewer's buffers.
    get_buffer_by_name = function(_, entry)
      return "outline://" .. from_entry.path(entry, false, false)
    end,
    define_preview = function(self, entry)
      local path = from_entry.path(entry, true, false)
      if not path or path == "" then
        return
      end
      local lines, highlights = outline(path)
      local bufnr = self.state.bufnr
      vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
      for lnum, line_hls in ipairs(highlights) do
        for _, hl in ipairs(line_hls) do
          if hl[3] then
            vim.api.nvim_buf_set_extmark(bufnr, ns, lnum - 1, hl[1], {
              end_col = hl[2] == -1 and #lines[lnum] or hl[2],
              hl_group = hl[3],
            })
          end
        end
      end
    end,
  })
end

return M
