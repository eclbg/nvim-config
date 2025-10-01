local M = {}

function M.new_prompt_for_amp(initial_text)
  local buf = vim.api.nvim_create_buf(false, true)
  
  if initial_text then
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, initial_text)
  end

  local width = math.floor(vim.o.columns * 0.8)
  local height = math.floor(vim.o.lines * 0.6)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = 'editor',
    width = width,
    height = height,
    row = row,
    col = col,
    style = 'minimal',
    border = 'rounded',
    title = ' Amp Prompt ',
    title_pos = 'center',
  })

  vim.api.nvim_buf_set_option(buf, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(buf, 'bufhidden', 'wipe')
  vim.api.nvim_buf_set_option(buf, 'filetype', 'markdown')

  local function close_and_send()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local prompt = table.concat(lines, '\n')
    vim.api.nvim_win_close(win, true)

    if prompt ~= '' then
      require('amp.message').send_message(prompt)
    end
  end

  local function close_and_discard()
    vim.api.nvim_win_close(win, true)
  end

  vim.keymap.set('n', '<C-s>', close_and_send, { buffer = buf, silent = true })
  vim.keymap.set('n', '<Esc>', close_and_discard, { buffer = buf, silent = true })

  vim.cmd('startinsert')
end

vim.api.nvim_create_user_command('NewPromptForAmp', function(opts)
  local initial_text = nil
  if opts.range > 0 then
    local start_line = opts.line1
    local end_line = opts.line2
    local filepath = vim.api.nvim_buf_get_name(0)
    local location = string.format("%s#L%d-L%d", filepath, start_line, end_line)
    
    initial_text = { location, "" }
    local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
    for _, line in ipairs(lines) do
      table.insert(initial_text, line)
    end
  end
  M.new_prompt_for_amp(initial_text)
end, { range = true })

return M
