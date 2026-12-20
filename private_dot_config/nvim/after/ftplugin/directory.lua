-- tpope/vim-vinegar-style mappings for Neovim's native `directory` buffer (dir.lua).

local function current_dir()
  local dir = vim.api.nvim_buf_get_name(0)
  if dir == '' then
    return ''
  end
  if #dir > 1 and dir:sub(-1) == '/' then
    dir = dir:sub(1, -2)
  end
  return dir
end

---Collect full paths for [count] entries starting at the cursor line.
---@param count integer
---@return string[]
local function selected_paths(count)
  local dir = current_dir()
  if dir == '' then
    return {}
  end

  local row = vim.api.nvim_win_get_cursor(0)[1]
  local lines = vim.api.nvim_buf_get_lines(0, row - 1, row - 1 + count, false)
  local paths = {}

  for _, line in ipairs(lines) do
    if line ~= '' then
      local full = dir == '/' and ('/' .. line) or (dir .. '/' .. line)
      paths[#paths + 1] = full
    end
  end

  return paths
end

local map_opts = { buffer = true, silent = true }

-- `.` pre-populates the command line with the relative path(s) of [count] entries
-- and moves the cursor right after `:` so you can type a command (e.g. !chmod +x, grep).
vim.keymap.set('n', '.', function()
  local paths = selected_paths(math.max(1, vim.v.count))
  if #paths == 0 then
    return
  end

  local escaped = {}
  for i, path in ipairs(paths) do
    escaped[i] = vim.fn.fnameescape(vim.fn.fnamemodify(path, ':~:.'))
  end

  local keys = vim.api.nvim_replace_termcodes(
    ': ' .. table.concat(escaped, ' ') .. '<Home>',
    true,
    false,
    true
  )
  vim.api.nvim_feedkeys(keys, 'n', false)
end, vim.tbl_extend('force', map_opts, { desc = 'Cmdline with entry path(s)' }))

-- `y.` yanks the absolute path(s) of [count] entries into the active register.
vim.keymap.set('n', 'y.', function()
  local paths = selected_paths(math.max(1, vim.v.count))
  if #paths == 0 then
    return
  end

  local abs = {}
  for i, path in ipairs(paths) do
    abs[i] = vim.fn.fnamemodify(path, ':p')
  end

  vim.fn.setreg(vim.v.register, table.concat(abs, '\n'))
  vim.notify(('Yanked %d path(s)'):format(#abs), vim.log.levels.INFO)
end, vim.tbl_extend('force', map_opts, { desc = 'Yank absolute path(s)' }))

-- `~` opens the user's home directory.
vim.keymap.set('n', '~', function()
  local home = vim.uv.os_homedir() or vim.env.HOME
  if home and home ~= '' then
    vim.cmd.edit(vim.fn.fnameescape(home))
  end
end, vim.tbl_extend('force', map_opts, { desc = 'Open home directory' }))

-- `cd` changes Neovim's working directory to the displayed directory.
vim.keymap.set('n', 'cd', function()
  local dir = current_dir()
  if dir == '' then
    return
  end

  vim.cmd.cd(vim.fn.fnameescape(dir))
  vim.notify('cd ' .. vim.fn.getcwd(), vim.log.levels.INFO)
end, vim.tbl_extend('force', map_opts, { desc = 'Set cwd to displayed directory' }))

local undo = table.concat({
  'exe "silent! nunmap <buffer> ."',
  'exe "silent! nunmap <buffer> y."',
  'exe "silent! nunmap <buffer> ~"',
  'exe "silent! nunmap <buffer> cd"',
}, ' | ')
if vim.b.undo_ftplugin and vim.b.undo_ftplugin ~= '' then
  vim.b.undo_ftplugin = vim.b.undo_ftplugin .. ' | ' .. undo
else
  vim.b.undo_ftplugin = undo
end
