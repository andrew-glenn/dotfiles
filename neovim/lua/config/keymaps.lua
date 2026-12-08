-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Toggle markdown checkboxes: - [ ] ↔ - [x]
vim.keymap.set("n", "<leader>x", function()
  local line = vim.api.nvim_get_current_line()
  if line:match("%- %[ %]") then
    vim.api.nvim_set_current_line((line:gsub("%- %[ %]", "- [x]", 1)))
  elseif line:match("%- %[x%]") then
    vim.api.nvim_set_current_line((line:gsub("%- %[x%]", "- [ ]", 1)))
  end
end, { desc = "Toggle checkbox" })