-- ─── Markdown editing experience ─────────────────────────────────────
-- Overrides LazyVim's extras/lang/markdown defaults with a tuned config
-- for prose editing, render-markdown visuals, and concealment.

return {
  -- ── render-markdown: the main event ────────────────────────────────
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      -- render in normal, command, and terminal modes
      render_modes = { "n", "c", "t" },

      -- ── Headings ───────────────────────────────────────────────────
      heading = {
        sign = false,
        -- Nerd Font icons per heading level (h1–h6)
        icons = { "󰎤 ", "󰎧 ", "󰎪 ", "󰎭 ", "󰎱 ", "󰎳 " },
        -- Background extends across heading text only — not the full terminal width.
        -- Full-width bars are overwhelming on wide terminals.
        width = "block",
        right_pad = 2,
        -- No border bars — the background color is enough visual weight.
        border = false,
      },

      -- ── Code blocks ────────────────────────────────────────────────
      code = {
        sign = false,
        width = "block",
        right_pad = 1,
        left_pad = 1,
        border = "thin",
        -- Show language label with icon
        language_icon = true,
        language_name = true,
      },

      -- ── Horizontal rules ───────────────────────────────────────────
      dash = {
        icon = "─",
        width = "full",
      },

      -- ── Tables ─────────────────────────────────────────────────────
      pipe_table = {
        preset = "round",
        cell = "padded",
        border_enabled = true,
        style = "full",
      },

      -- ── Checkboxes ─────────────────────────────────────────────────
      checkbox = {
        enabled = true,
        unchecked = { icon = "󰄱 ", highlight = "RenderMarkdownUnchecked" },
        checked = { icon = "󰱒 ", highlight = "RenderMarkdownChecked" },
        custom = {
          todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
          canceled = { raw = "[~]", rendered = "󰰱 ", highlight = "RenderMarkdownError" },
        },
      },

      -- ── Bullets ────────────────────────────────────────────────────
      bullet = {
        icons = { "●", "○", "◆", "◇" },
        right_pad = 1,
      },

      -- ── Block quotes ───────────────────────────────────────────────
      quote = {
        icon = "▋",
        repeat_linebreak = true,
      },

      -- ── Links ──────────────────────────────────────────────────────
      link = {
        hyperlink = "󰌹 ",
        image = "󰥶 ",
        email = "󰀓 ",
        -- Amazon internal link patterns
        custom = {
          web = { pattern = "^http", icon = "󰖟 " },
          github = { pattern = "github%.com", icon = "󰊤 " },
          slack = { pattern = "slack%.com", icon = "󰒱 " },
          quip = { pattern = "quip%-amazon%.com", icon = "󰈙 " },
          wiki = { pattern = "w%.amazon%.com", icon = "󰖬 " },
          code = { pattern = "code%.amazon%.com", icon = " " },
          sim = { pattern = "sim%.amazon%.com", icon = "󰠲 " },
          youtube = { pattern = "youtube%.com", icon = "󰗃 " },
        },
      },

      -- ── Inline highlight (==text==) ────────────────────────────────
      inline_highlight = {
        enabled = true,
      },

      -- ── LaTeX ──────────────────────────────────────────────────────
      latex = {
        enabled = true,
      },

      -- ── Callouts (>[!NOTE], etc.) ──────────────────────────────────
      -- Defaults are already excellent — GitHub + Obsidian callouts all work.
      -- Just leaving this explicit so it's clear they're active.

      -- ── Concealment ────────────────────────────────────────────────
      -- render-markdown manages conceallevel via win_options.
      -- When rendered: conceallevel=3 hides markup completely.
      -- When raw (insert mode): reverts to user default.
      win_options = {
        conceallevel = {
          default = 0,
          rendered = 3,
        },
        concealcursor = {
          default = "",
          rendered = "",
        },
      },

      -- Anti-conceal: reveal markup near the cursor so you can edit naturally
      anti_conceal = {
        enabled = true,
        -- Show markup on the cursor line and 1 line above/below
        above = 1,
        below = 1,
        ignore = {
          code_background = true,
          sign = true,
          virtual_lines = true,
        },
      },
    },
  },

  -- ── nvim-lint: point markdownlint-cli2 at our global config ─────────
  -- markdownlint-cli2 does NOT walk parent dirs for config. Without this,
  -- every markdown file outside a project with its own config gets the
  -- default ruleset (MD013 on every line = unreadable prose).
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      local lint = require("lint")
      lint.linters["markdownlint-cli2"] = vim.tbl_deep_extend("force", lint.linters["markdownlint-cli2"] or {}, {
        args = { "--config", vim.fn.expand("~/.markdownlint-cli2.yaml"), "--" },
      })
    end,
  },

  -- ── Markdown filetype settings ─────────────────────────────────────
  {
    "LazyVim/LazyVim",
    opts = function()
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("markdown_prose_settings", { clear = true }),
        pattern = { "markdown", "markdown.mdx" },
        callback = function()
          vim.opt_local.spell = true
          vim.opt_local.spelllang = "en_us"
        end,
      })
    end,
  },
}
