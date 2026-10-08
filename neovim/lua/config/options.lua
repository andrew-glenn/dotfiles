-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
--- :wq opts.rocks.enabled = false
---

-- Use basedpyright as the Python LSP instead of the default pyright.
-- pyright is distributed only as a Node package; this container ships no node
-- runtime (see the session image Dockerfile), so pyright can never start.
-- basedpyright is a pure-Python, pip-installable drop-in and is baked into the
-- image. LazyVim's python extra reads this global at module-load time, so it
-- MUST be set here in options.lua (sourced before lazy.nvim sets up plugins),
-- not in a plugin spec.
vim.g.lazyvim_python_lsp = "basedpyright"
