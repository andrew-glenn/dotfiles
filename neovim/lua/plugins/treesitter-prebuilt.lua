-- Pin nvim-treesitter's parser set to exactly what the session image prebuilds
-- and seeds onto the config volume, so Neovim NEVER tries to install (clone +
-- compile) a parser on the fly when a file is opened.
--
-- Background: this config pins nvim-treesitter to its `main` branch (see
-- lazy-lock.json). On the main branch, LazyVim's treesitter spec installs any
-- parser from `ensure_installed` that is missing on startup — a live tarball
-- download + C compile. On a fresh/cold session container that means the first
-- open of every filetype stalls compiling a parser, and on the container's
-- Neovim (0.11.x) the installer path even errors outright (it calls the 0.12-
-- only `vim.list.unique`). Both are exactly the "goes sideways on open" problem
-- we are eliminating.
--
-- The image bakes a prebuilt parser set into /etc/nvim-cache and the entrypoint
-- seeds it into $XDG_DATA_HOME/nvim/site/parser on first start. For that to be
-- airtight, `ensure_installed` must contain NOTHING that isn't in that baked
-- set — otherwise LazyVim sees the extra parser as "missing" and triggers the
-- very install/compile we are trying to avoid. So we REPLACE the merged
-- `ensure_installed` (LazyVim core list + lang-extra additions) with the exact
-- prebuilt set below. Keep this list in sync with the image's parser-build.lua
-- and the entrypoint seed.
--
-- mason.nvim uses `opts_extend = { "ensure_installed" }` and so does the
-- treesitter spec, which means a plain table override would be *appended* to
-- the merged list, not replace it. We therefore overwrite it from a function
-- opts (which runs last, after the extras have appended their parsers).

-- The canonical prebuilt parser set. MUST match the image build + seed.
local prebuilt = {
  "go",
  "gomod",
  "gowork",
  "gosum",
  "java",
  "julia",
  "python",
  "yaml",
  "markdown",
  "markdown_inline",
  "lua",
  "luadoc",
  "vim",
  "vimdoc",
  "bash",
  "json",
  "regex",
  "query",
  "diff",
  "gitcommit",
  "toml",
  "c",
}

return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- Replace, don't extend: anything left in here that is not prebuilt would
      -- be auto-installed (compiled) on startup, which is the whole point we
      -- are removing.
      opts.ensure_installed = vim.deepcopy(prebuilt)
    end,
  },
}
