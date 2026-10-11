-- notes-c64.lua
-- Usability + aesthetic tweaks for reviewing the markdown vault in ~/.config/notes.
--
-- What this adds:
--   * render-markdown.nvim  -> in-editor rendering (headings, bullets, code, conceal)
--   * A C64-style monochrome green-on-black highlight overlay, applied *only*
--     when viewing markdown (so your normal coding colorscheme is untouched).
--   * Zen reading mode nicer defaults for markdown.
--   * <leader>fn / <leader>sn -> quick find/grep rooted at the notes vault.
--
-- Everything here is dependency-light: the C64 overlay is pure highlight
-- commands (no extra colorscheme download required). render-markdown and
-- zen-mode are already pinned in this config's lazy-lock.json.

local NOTES_DIR = vim.fn.expand("~/.config/notes")

-- ---------------------------------------------------------------------------
-- C64 green-on-black palette (classic VIC-II-ish greens on near-black).
-- ---------------------------------------------------------------------------
local C64 = {
  bg       = "#0a0f0a", -- near-black with a faint green cast
  bg_alt   = "#0f160f", -- code block / float background
  green    = "#33ff66", -- primary phosphor green
  green_hi = "#8bffa8", -- bright (headings / emphasis)
  green_lo = "#1f9f44", -- dim (comments / punctuation / conceal)
  amber    = "#ffcc33", -- rare accent (links), optional C64 "amber monitor" nod
}

local function apply_c64()
  local set = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- Base editor surfaces
  set("Normal",        { fg = C64.green, bg = C64.bg })
  set("NormalNC",      { fg = C64.green, bg = C64.bg })
  set("NormalFloat",   { fg = C64.green, bg = C64.bg_alt })
  set("FloatBorder",   { fg = C64.green_lo, bg = C64.bg_alt })
  set("SignColumn",    { bg = C64.bg })
  set("EndOfBuffer",   { fg = C64.bg })
  set("LineNr",        { fg = C64.green_lo, bg = C64.bg })
  set("CursorLineNr",  { fg = C64.green_hi, bg = C64.bg, bold = true })
  set("CursorLine",    { bg = C64.bg_alt })
  set("Visual",        { fg = C64.bg, bg = C64.green })
  set("Comment",       { fg = C64.green_lo, italic = false })

  -- Generic markdown-ish syntax
  set("Title",         { fg = C64.green_hi, bold = true })
  set("Special",       { fg = C64.green_hi })
  set("String",        { fg = C64.green })
  set("Identifier",    { fg = C64.green })
  set("Statement",     { fg = C64.green_hi, bold = true })
  set("Underlined",    { fg = C64.amber, underline = true })

  -- Treesitter markdown groups
  set("@markup.heading",            { fg = C64.green_hi, bold = true })
  set("@markup.heading.1.markdown", { fg = C64.green_hi, bold = true })
  set("@markup.heading.2.markdown", { fg = C64.green_hi, bold = true })
  set("@markup.strong",             { fg = C64.green_hi, bold = true })
  set("@markup.italic",             { fg = C64.green, italic = true })
  set("@markup.raw",                { fg = C64.green, bg = C64.bg_alt })
  set("@markup.raw.block.markdown", { fg = C64.green, bg = C64.bg_alt })
  set("@markup.list",               { fg = C64.green_lo })
  set("@markup.link",               { fg = C64.amber })
  set("@markup.link.url",           { fg = C64.amber, underline = true })
  set("@markup.quote",              { fg = C64.green_lo, italic = true })

  -- render-markdown.nvim surfaces (if the plugin is loaded)
  set("RenderMarkdownH1Bg",   { fg = C64.green_hi, bg = C64.bg_alt, bold = true })
  set("RenderMarkdownH2Bg",   { fg = C64.green_hi, bg = C64.bg_alt, bold = true })
  set("RenderMarkdownH3Bg",   { fg = C64.green, bg = C64.bg_alt })
  set("RenderMarkdownCode",   { bg = C64.bg_alt })
  set("RenderMarkdownBullet", { fg = C64.green_lo })
  set("RenderMarkdownDash",   { fg = C64.green_lo })
end

-- Track whether we've swapped into C64 mode so we can restore on leaving notes.
local saved_colorscheme = nil

local function enter_c64()
  if not saved_colorscheme then
    saved_colorscheme = vim.g.colors_name
  end
  apply_c64()
  vim.opt_local.cursorline = true
  vim.opt_local.spell = true
  vim.opt_local.conceallevel = 2
end

local function leave_c64()
  if saved_colorscheme then
    pcall(vim.cmd.colorscheme, saved_colorscheme)
    saved_colorscheme = nil
  end
end

local function is_in_notes(path)
  return path ~= "" and path:sub(1, #NOTES_DIR) == NOTES_DIR
end

return {
  -- 1) In-editor markdown rendering -----------------------------------------
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "markdown.mdx" },
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {
      heading = { sign = false },
      code = { sign = false, width = "block", left_pad = 1, right_pad = 1 },
      bullet = { icons = { "• ", "◦ ", "▸ ", "▪ " } },
    },
  },

  -- 2) Zen reading mode already exists (zen.lua); nudge nicer defaults for md.
  {
    "folke/zen-mode.nvim",
    optional = true,
    opts = {
      window = { width = 92, options = { number = false, relativenumber = false } },
    },
  },

  -- 3) Wire up autocmds + keymaps via a tiny config-only spec ---------------
  {
    "LazyVim/LazyVim",
    opts = function()
      local grp = vim.api.nvim_create_augroup("NotesC64", { clear = true })

      -- Apply / restore the C64 overlay when entering/leaving notes markdown.
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
        group = grp,
        pattern = "*.md",
        callback = function(ev)
          if vim.bo[ev.buf].filetype == "markdown" and is_in_notes(vim.api.nvim_buf_get_name(ev.buf)) then
            enter_c64()
          end
        end,
      })
      vim.api.nvim_create_autocmd("BufLeave", {
        group = grp,
        pattern = "*.md",
        callback = function(ev)
          if is_in_notes(vim.api.nvim_buf_get_name(ev.buf)) then
            leave_c64()
          end
        end,
      })

      -- Quick find/grep scoped to the notes vault (uses snacks.picker,
      -- this config's active picker; falls back to telescope if present).
      vim.keymap.set("n", "<leader>fn", function()
        local ok, snacks = pcall(require, "snacks")
        if ok and snacks.picker then
          snacks.picker.files({ cwd = NOTES_DIR, title = "Notes · files" })
        else
          local tok, tb = pcall(require, "telescope.builtin")
          if tok then tb.find_files({ cwd = NOTES_DIR }) end
        end
      end, { desc = "Find in notes vault" })
      vim.keymap.set("n", "<leader>sn", function()
        local ok, snacks = pcall(require, "snacks")
        if ok and snacks.picker then
          snacks.picker.grep({ cwd = NOTES_DIR, title = "Notes · grep" })
        else
          local tok, tb = pcall(require, "telescope.builtin")
          if tok then tb.live_grep({ cwd = NOTES_DIR }) end
        end
      end, { desc = "Grep notes vault" })
    end,
  },
}
