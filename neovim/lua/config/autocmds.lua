-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- ─── Per-filetype colorscheme ────────────────────────────────────────
-- Uses BufEnter + FileType so every buffer switch re-evaluates.
-- BufEnter handles navigation between existing buffers.
-- FileType handles initial file open (ft isn't set yet at BufEnter time).
local prose_scheme = "kanagawa-wave"
local default_scheme = "moonfly"

local function apply_colorscheme()
  local ft = vim.bo.filetype
  if ft == "" then
    return
  end
  local target = (ft == "markdown" or ft == "markdown.mdx") and prose_scheme or default_scheme
  if vim.g.colors_name ~= target then
    vim.cmd.colorscheme(target)
  end
end

vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
  group = vim.api.nvim_create_augroup("filetype_colorscheme", { clear = true }),
  callback = apply_colorscheme,
})

-- ─── Auto-reload markdown files changed externally ───────────────────
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = vim.api.nvim_create_augroup("md_autoread", { clear = true }),
  pattern = { "*.md" },
  command = "checktime",
})

-- ─── Dim + strikethrough checked markdown checkboxes ─────────────────
vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "TextChanged", "InsertLeave" }, {
  group = vim.api.nvim_create_augroup("md_checkbox_dim", { clear = true }),
  pattern = { "*.md" },
  callback = function()
    vim.fn.clearmatches()
    -- re-apply the markdown-todo.nvim highlights first (if loaded)
    pcall(function()
      local todo = require("markdown-todo")
      -- trigger its set_hl via a fresh BufWinEnter-like path
    end)
    -- strikethrough + dim for - [x] lines
    vim.api.nvim_set_hl(0, "CheckboxDone", { strikethrough = true, fg = "#606060" })
    vim.fn.matchadd("CheckboxDone", [[.*\- \[x\].*]])
  end,
})