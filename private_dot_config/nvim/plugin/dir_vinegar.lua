if vim.g.loaded_dir_vinegar then
  return
end
vim.g.loaded_dir_vinegar = true

-- Open the parent directory from any buffer using Neovim's native dir.lua plugin.
-- Supports {count}- (1- opens cwd, higher counts ascend that many levels).
vim.keymap.set('n', '-', '<Plug>(nvim-dir-up)', { desc = 'Open parent directory' })
