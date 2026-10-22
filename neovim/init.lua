-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
vim.opt.relativenumber = false
vim.opt.cursorline = true
vim.cmd([[hi CursorLineNr ctermfg=Yellow guifg=#f5ee27 gui=bold]])
vim.cmd([[hi clear CursorLine]])
vim.cmd([[hi CursorLine cterm=underline gui=underline]])
--vim.api.nvim_set_hl(0, "CursorLine", { ctermbg = "Red", force = true })
-- Optional: link CursorLineNr to CursorLine background
--vim.api.nvim_set_hl(0, "CursorLineNr", { ctermbg = "Red" })

--vim.highlight
--vim.g.moonflyCursorColor = true
--highlight(0, "CursorLine", { bg = grey62 })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "markdown.mdx" },
  callback = function()
    -- Soft wrap for long-form prose: wrap visually at word boundaries and keep
    -- continuation lines indented, so nothing is rewritten on disk.
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.showbreak = "↪ "

    -- Move by visual line when wrapped, so j/k behave intuitively in long paragraphs.
    vim.keymap.set("n", "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, buffer = true })
    vim.keymap.set("n", "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, buffer = true })

    -- textwidth is kept only so `gq` can reflow a paragraph on demand.
    -- The markdown ftplugin adds "t" to formatoptions, which auto-hard-wraps
    -- while typing and silently splits long table rows and mermaid lines.
    vim.opt_local.textwidth = 90
    vim.opt_local.formatoptions:remove("t")
    vim.opt_local.formatoptions:remove("a")
  end,
})
