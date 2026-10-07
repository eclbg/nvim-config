local M = {}
local original_sorters = setmetatable({}, { __mode = "k" })

-- "query  tests/  generated" searches for query and excludes either literal path substring.
function M.parse(prompt)
  local parts = vim.split(prompt, "  +")
  local query = table.remove(parts, 1)
  local exclusions = {}
  for _, part in ipairs(parts) do
    local term = vim.trim(part)
    if term ~= "" then
      table.insert(exclusions, term)
    end
  end
  return query, exclusions
end

function M.attach(prompt_bufnr)
  local picker = require("telescope.actions.state").get_current_picker(prompt_bufnr)
  local exclusions = {}

  -- Each picker owns its exclusions; only the search portion reaches the finder/sorter.
  picker._on_input_filter_cb = function(prompt)
    local query
    query, exclusions = M.parse(prompt)
    return { prompt = query }
  end

  -- Resume reuses the sorter: replace our filter rather than stacking old exclusions.
  local original = original_sorters[picker.sorter]
  if not original then
    original = { filter = picker.sorter.filter_function, highlighter = picker.sorter.highlighter }
    original_sorters[picker.sorter] = original
  end
  local filter = original.filter
  picker.sorter.filter_function = function(sorter, prompt, entry, ...)
    for _, term in ipairs(exclusions) do
      if entry.filename:find(term, 1, true) then
        return -1, prompt
      end
    end
    if filter then
      return filter(sorter, prompt, entry, ...)
    end
    return 0, prompt
  end
  local highlighter = original.highlighter
  if highlighter then
    picker.sorter.highlighter = function(sorter, prompt, display)
      local query = M.parse(prompt)
      return highlighter(sorter, query, display)
    end
  end
  return true
end

return M
