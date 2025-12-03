local M = {}

-- Generate Python test path in the format: path/to/file.py::ClassName::method_name
M.get_python_test_path = function()
  local ts_utils = require("nvim-treesitter.ts_utils")
  local parsers = require("nvim-treesitter.parsers")

  -- Check if we're in a Python file
  if vim.bo.filetype ~= "python" then
    return nil
  end

  -- Get the current buffer's file path
  local filepath = vim.fn.expand("%:p")
  if filepath == "" then
    return nil
  end

  -- Convert absolute path to relative path
  local relative_path = filepath
  
  -- First, try to find worktrees/ in the path
  local worktree_match = filepath:match("(worktrees/[^/]+)/(.+)$")
  if worktree_match then
    relative_path = filepath:match("worktrees/[^/]+/(.+)$")
  else
    -- Fall back to finding .git directory
    local current_dir = vim.fn.fnamemodify(filepath, ":h")
    while current_dir ~= "/" do
      if vim.fn.isdirectory(current_dir .. "/.git") == 1 then
        relative_path = filepath:sub(#current_dir + 2) -- +2 to skip the leading slash
        break
      end
      current_dir = vim.fn.fnamemodify(current_dir, ":h")
    end
  end

  -- Get the parser for the current buffer
  local parser = parsers.get_parser()
  if not parser then
    return nil
  end

  -- Get the syntax tree
  local tree = parser:parse()[1]
  if not tree then
    return nil
  end

  -- Get current node at cursor
  local node = ts_utils.get_node_at_cursor()
  if not node then
    return nil
  end

  local class_name = nil
  local method_name = nil

  -- Traverse up the tree to find method and class
  ---@type TSNode?
  local current = node
  while current do
    local node_type = current:type()

    -- Check for function/method definition
    if node_type == "function_definition" and not method_name then
      local name_node = current:field("name")[1]
      if name_node then
        method_name = vim.treesitter.get_node_text(name_node, 0)
      end
    end

    -- Check for class definition
    if node_type == "class_definition" and not class_name then
      local name_node = current:field("name")[1]
      if name_node then
        class_name = vim.treesitter.get_node_text(name_node, 0)
      end
    end

    -- Move up the tree
    current = current:parent()
  end

  -- Build the test path
  local parts = {relative_path}

  if class_name then
    table.insert(parts, "::" .. class_name)
  end

  if method_name then
    table.insert(parts, "::" .. method_name)
  end

  return table.concat(parts)
end

-- Copy Python test path to clipboard
M.copy_python_test_path = function(verbose)
  local test_path = M.get_python_test_path()
  if test_path then
    local pytest_flags = verbose and "-s --log-level=INFO" or "--quiet --show-capture=no -rA"
    local full_command = "TB_TEST_SHARED_ENV=true pytest " .. test_path .. " " .. pytest_flags
    vim.fn.setreg("+", full_command)
    vim.notify("Copied: " .. full_command)
  else
    vim.notify("Could not generate Python test path", vim.log.levels.WARN)
  end
end

-- Create command
vim.api.nvim_create_user_command('CopyPythonTestPath', function(opts)
  M.copy_python_test_path(opts.args == 'verbose')
end, { nargs = '?' })

return M
