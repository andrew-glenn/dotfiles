-- ─── Zen Mode — distraction-free prose writing ──────────────────────
return {
  {
    "folke/twilight.nvim",
    cmd = "Twilight",
    opts = {
      dimming = { alpha = 0.4 },
      -- Only dim code blocks and headings you're not near, leave prose readable
      context = 15,
    },
  },
  {
    "folke/zen-mode.nvim",
    cmd = "ZenMode",
    keys = {
      { "<leader>z", "<cmd>ZenMode<cr>", desc = "Zen Mode" },
    },
    opts = {
      window = {
        width = 90,
        options = {
          signcolumn = "no",
          number = false,
          relativenumber = false,
          cursorline = true,
          foldcolumn = "0",
          list = false,
        },
      },
      plugins = {
        twilight = { enabled = true },
        gitsigns = { enabled = false },
        -- Ghostty-specific: dim the terminal slightly outside zen
        kitty = { enabled = false },
        alacritty = { enabled = false },
      },
      -- Callback to set prose-friendly options on enter/leave
      on_open = function(win)
        -- Bump padding via window width (zen-mode handles centering)
        vim.wo[win].wrap = true
        vim.wo[win].linebreak = true
        vim.wo[win].breakindent = true
      end,
      on_close = function()
        -- Restore is automatic — zen-mode saves/restores window options
      end,
    },
  },
}
