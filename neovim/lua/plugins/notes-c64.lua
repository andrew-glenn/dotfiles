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
-- "Phosphor + color" palette.
--
-- Spirit of a C64 / green-phosphor monitor (dark background, green body text
-- and UI chrome) but running on a modern true-color terminal (Kitty), so
-- markdown's *semantic* elements get real, tasteful color differentiation
-- instead of being flattened into a single green. Body prose stays green so it
-- still reads as a monochrome terminal; structure (headings, links, code,
-- emphasis, quotes) picks up a small curated accent set tuned for this bg.
-- ---------------------------------------------------------------------------
local C64 = {
  -- Phosphor-green monochrome base
  bg       = "#0a0f0a", -- near-black with a faint green cast
  bg_alt   = "#0f1a10", -- code block / float background (slightly lifted)
  bg_h1    = "#10251a", -- H1 heading background wash
  bg_h2    = "#0f1f17", -- H2 heading background wash
  green    = "#33ff66", -- primary phosphor green (body text)
  green_hi = "#9dffb8", -- bright green (strong emphasis)
  green_lo = "#1f9f44", -- dim green (punctuation / conceal / borders)

  -- Modern accent set (readable on the dark green-tinted bg)
  cyan     = "#4fe3d0", -- headings / structure
  cyan_hi  = "#8ff5e8", -- top-level heading
  amber    = "#ffcc33", -- links
  gold     = "#ffe08a", -- emphasis / bold
  magenta  = "#ff79c6", -- inline code, special tokens
  blue     = "#82aaff", -- list markers / quotes accent
  slate    = "#6c8a7a", -- comments / muted meta (green-leaning grey)
  aside    = "#d7a65a", -- `// ...` personal margin notes (muted amber)
}

local function apply_c64()
  local set = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- Base editor surfaces: stay monochrome green so it reads as a phosphor
  -- terminal. Body prose / plain text is green; chrome is dim green.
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
  set("Comment",       { fg = C64.slate, italic = true })

  -- Generic syntax groups (markdown inline tokens often map through these)
  set("Title",         { fg = C64.cyan_hi, bold = true })
  set("Special",       { fg = C64.cyan })
  set("String",        { fg = C64.green })
  set("Identifier",    { fg = C64.green })
  set("Statement",     { fg = C64.cyan, bold = true })
  set("Underlined",    { fg = C64.amber, underline = true })

  -- Treesitter markdown groups: this is where the color lives. Headings in
  -- cyan (H1 brightest), emphasis in gold, inline code magenta, links amber,
  -- lists/quotes blue-ish. Body text falls through to Normal (green).
  set("@markup.heading.1.markdown", { fg = C64.cyan_hi, bold = true })
  set("@markup.heading.2.markdown", { fg = C64.cyan, bold = true })
  set("@markup.heading.3.markdown", { fg = C64.cyan })
  set("@markup.heading.4.markdown", { fg = C64.cyan, italic = true })
  set("@markup.heading.5.markdown", { fg = C64.slate, bold = true })
  set("@markup.heading.6.markdown", { fg = C64.slate })
  set("@markup.heading",            { fg = C64.cyan, bold = true })
  set("@markup.strong",             { fg = C64.gold, bold = true })
  set("@markup.italic",             { fg = C64.gold, italic = true })
  set("@markup.strikethrough",      { fg = C64.slate, strikethrough = true })
  set("@markup.raw",                { fg = C64.magenta, bg = C64.bg_alt })
  set("@markup.raw.block.markdown", { fg = C64.green, bg = C64.bg_alt })
  set("@markup.list",               { fg = C64.blue })
  set("@markup.list.checked",       { fg = C64.cyan })
  set("@markup.list.unchecked",     { fg = C64.green_lo })
  set("@markup.link",               { fg = C64.amber })
  set("@markup.link.label",         { fg = C64.amber, bold = true })
  set("@markup.link.url",           { fg = C64.slate, underline = true })
  set("@markup.quote",              { fg = C64.blue, italic = true })
  -- Treesitter sometimes routes code fences / punctuation through these:
  set("@label.markdown",            { fg = C64.cyan })
  set("@punctuation.special.markdown", { fg = C64.green_lo })

  -- render-markdown.nvim surfaces: tint each heading level + its background
  -- wash to match the treesitter colors, so rendered mode and raw mode agree.
  set("RenderMarkdownH1",     { fg = C64.cyan_hi, bold = true })
  set("RenderMarkdownH2",     { fg = C64.cyan, bold = true })
  set("RenderMarkdownH3",     { fg = C64.cyan })
  set("RenderMarkdownH4",     { fg = C64.cyan, italic = true })
  set("RenderMarkdownH5",     { fg = C64.slate, bold = true })
  set("RenderMarkdownH6",     { fg = C64.slate })
  set("RenderMarkdownH1Bg",   { fg = C64.cyan_hi, bg = C64.bg_h1, bold = true })
  set("RenderMarkdownH2Bg",   { fg = C64.cyan, bg = C64.bg_h2, bold = true })
  set("RenderMarkdownH3Bg",   { fg = C64.cyan, bg = C64.bg_alt })
  set("RenderMarkdownH4Bg",   { fg = C64.cyan, bg = C64.bg_alt })
  set("RenderMarkdownCode",        { bg = C64.bg_alt })
  set("RenderMarkdownCodeInline",  { fg = C64.magenta, bg = C64.bg_alt })
  set("RenderMarkdownBullet", { fg = C64.blue })
  set("RenderMarkdownDash",   { fg = C64.green_lo })
  set("RenderMarkdownQuote",  { fg = C64.blue })
  set("RenderMarkdownLink",   { fg = C64.amber })
  set("RenderMarkdownChecked",   { fg = C64.cyan })
  set("RenderMarkdownUnchecked", { fg = C64.green_lo })
  set("RenderMarkdownTableHead", { fg = C64.cyan })
  set("RenderMarkdownTableRow",  { fg = C64.green })

  -- Personal `// ...` margin notes (see enter_c64 for the syntax match).
  set("NotesAside", { fg = C64.aside, italic = true })
end

-- Add the `// ...` aside highlight to the current buffer.
--
-- "inline-safe": the `//` must be at the very start of the line (allowing
-- leading whitespace) OR preceded by whitespace, so trailing asides like
--   some prose  // this is my note
-- match, but URLs like http:// do NOT (the // there follows a ':').
-- Highlighting runs from `//` to end of line.
local function add_aside_syntax(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  -- `syntax match` is buffer-local; scope it to this buffer's window cmds.
  -- \%(^\s*\|\s\)  -> start-of-line (indented) or a preceding space/tab
  -- \zs//.*$       -> begin the match at the // and run to EOL
  vim.api.nvim_buf_call(buf, function()
    -- containedin=ALL so it also lights up inside markdown regions.
    vim.cmd([[syntax match NotesAside /\%(^\s*\|\s\)\zs\/\/.*$/ containedin=ALL]])
  end)
end

-- Opt-out switch: set `vim.g.notes_c64_autozen = false` (e.g. in a local
-- config) to keep the colors/spell tweaks but skip auto zen-mode.
local function autozen_enabled()
  return vim.g.notes_c64_autozen ~= false
end

-- Is zen-mode currently open? folke/zen-mode exposes this via its view module.
local function zen_is_open()
  local ok, view = pcall(require, "zen-mode.view")
  return ok and view.is_open ~= nil and view.is_open()
end

-- Open zen-mode if it is available and not already open. Deferred slightly so
-- it runs after the buffer/window have settled (zen-mode creates a new window).
local function open_zen()
  if not autozen_enabled() then
    return
  end
  -- Skip in headless / no real UI (tests, --headless), where zen-mode's
  -- floating window is pointless and can error.
  if #vim.api.nvim_list_uis() == 0 then
    return
  end
  vim.schedule(function()
    local ok, zen = pcall(require, "zen-mode")
    if ok and not zen_is_open() then
      pcall(zen.open)
    end
  end)
end

local function close_zen()
  if zen_is_open() then
    pcall(function()
      require("zen-mode").close()
    end)
  end
end

-- Track whether we've swapped into C64 mode so we can restore on leaving notes.
local saved_colorscheme = nil

local function enter_c64()
  if not saved_colorscheme then
    saved_colorscheme = vim.g.colors_name
  end
  apply_c64()
  add_aside_syntax()
  vim.opt_local.cursorline = true
  vim.opt_local.spell = true
  vim.opt_local.conceallevel = 2
  open_zen()
end

local function leave_c64()
  close_zen()
  if saved_colorscheme then
    pcall(vim.cmd.colorscheme, saved_colorscheme)
    saved_colorscheme = nil
  end
end

local function is_in_notes(path)
  return path ~= "" and path:sub(1, #NOTES_DIR) == NOTES_DIR
end

-- ---------------------------------------------------------------------------
-- Highlight-and-comment, sidecar style.
--
-- Select text in a markdown doc, trigger the keybind, type a comment, and the
-- note is appended to a sidecar file next to the doc:  foo.md -> foo.notes.md
-- The source doc is never modified; each entry records the line range, a quote
-- of the selection, a timestamp, and your comment. This mirrors the
-- highlight-and-comment flow of modern editors while keeping the prose clean.
-- ---------------------------------------------------------------------------

-- Sidecar path for a given doc path: strip a trailing .md/.markdown and add
-- `.notes.md`. Non-markdown paths just get `.notes.md` appended.
local function sidecar_path(doc)
  local base = doc:gsub("%.markdown$", ""):gsub("%.md$", "")
  return base .. ".notes.md"
end

-- Return the visually-selected lines and the 1-based inclusive line range.
-- Uses the '< and '> marks, so this is meant to be called from a mapping that
-- fires while a visual selection is active (or just after it).
local function get_visual_selection()
  local srow = vim.fn.line("'<")
  local erow = vim.fn.line("'>")
  if srow == 0 or erow == 0 then
    return nil
  end
  if srow > erow then
    srow, erow = erow, srow
  end
  local lines = vim.api.nvim_buf_get_lines(0, srow - 1, erow, false)
  return { srow = srow, erow = erow, lines = lines }
end

-- Append a note entry to the sidecar for the current buffer's doc.
local function add_sidecar_note()
  local doc = vim.api.nvim_buf_get_name(0)
  if doc == "" then
    vim.notify("No file for this buffer — can't attach a note.", vim.log.levels.WARN)
    return
  end

  local sel = get_visual_selection()
  if not sel then
    vim.notify("Select some text first, then add a note.", vim.log.levels.WARN)
    return
  end

  vim.ui.input({ prompt = "Note: " }, function(comment)
    if not comment or comment == "" then
      return -- cancelled / empty
    end

    local side = sidecar_path(doc)
    local docname = vim.fn.fnamemodify(doc, ":t")
    local range = (sel.srow == sel.erow) and ("L" .. sel.srow)
      or ("L" .. sel.srow .. "-" .. sel.erow)
    local stamp = os.date("%Y-%m-%d %H:%M")

    -- Build the entry. The quoted selection goes in a blockquote so the
    -- sidecar itself renders nicely as markdown.
    local entry = {}
    local function push(s)
      entry[#entry + 1] = s
    end

    -- Create a header the first time we touch a fresh sidecar.
    if vim.fn.filereadable(side) == 0 then
      push("# Notes for " .. docname)
      push("")
      push("<!-- Sidecar notes. Each entry links back to a line range in the")
      push("     source doc. Generated by the notes highlight-and-comment flow. -->")
      push("")
    end

    push("## " .. range .. "  ·  " .. stamp)
    push("")
    for _, l in ipairs(sel.lines) do
      push("> " .. l)
    end
    push("")
    push(comment)
    push("")

    -- Append (create if missing).
    local existing = ""
    if vim.fn.filereadable(side) == 1 then
      existing = table.concat(vim.fn.readfile(side), "\n") .. "\n"
    end
    local out = vim.split(existing .. table.concat(entry, "\n") .. "\n", "\n", { plain = true })
    -- Drop a trailing empty element from the split so we don't grow blank lines.
    if out[#out] == "" then
      out[#out] = nil
    end
    local ok, err = pcall(vim.fn.writefile, out, side)
    if not ok then
      vim.notify("Failed to write sidecar: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    vim.notify("Note added → " .. vim.fn.fnamemodify(side, ":t") .. " (" .. range .. ")")
  end)
end

-- Open the sidecar for the current doc (creating an empty one if needed).
local function open_sidecar()
  local doc = vim.api.nvim_buf_get_name(0)
  if doc == "" then
    vim.notify("No file for this buffer.", vim.log.levels.WARN)
    return
  end
  local side = sidecar_path(doc)
  -- Open in a vertical split so you keep the doc in view.
  vim.cmd("vsplit " .. vim.fn.fnameescape(side))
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

  -- 2) Zen reading mode: nicer defaults for markdown, and re-apply the C64
  --    palette inside zen's window (zen can reset window-local highlights).
  {
    "folke/zen-mode.nvim",
    optional = true,
    opts = {
      window = {
        width = 92,
        options = { number = false, relativenumber = false, signcolumn = "no" },
      },
      on_open = function()
        -- Re-assert our highlights once zen has built its window.
        apply_c64()
      end,
    },
  },

  -- 3) Wire up autocmds + keymaps via a tiny config-only spec ---------------
  {
    "LazyVim/LazyVim",
    opts = function()
      local grp = vim.api.nvim_create_augroup("NotesC64", { clear = true })

      -- Decide state from whatever buffer we just entered. This is more
      -- robust than a separate BufLeave handler: moving *between* notes files
      -- keeps zen/colors (no flicker), and only leaving to a non-notes buffer
      -- tears them down. zen-mode's own float buffers are ignored so its
      -- windowing doesn't trip the "left notes" branch.
      local function is_notes_markdown(buf)
        return vim.bo[buf].filetype == "markdown"
          and is_in_notes(vim.api.nvim_buf_get_name(buf))
      end

      vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
        group = grp,
        callback = function(ev)
          local bt = vim.bo[ev.buf].buftype
          -- Ignore special/float buffers (zen scratch, pickers, help, etc.).
          if bt ~= "" then
            return
          end
          if is_notes_markdown(ev.buf) then
            enter_c64()
          else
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

      -- Highlight-and-comment: select text in visual mode, <leader>na, type a
      -- note; it lands in the doc's sidecar (foo.md -> foo.notes.md). <Esc>
      -- first so the '< '> marks are set for the just-made selection.
      vim.keymap.set("x", "<leader>na", function()
        -- Leave visual mode so the '< and '> marks reflect this selection,
        -- then run on the next tick once the marks are set.
        vim.api.nvim_feedkeys(
          vim.api.nvim_replace_termcodes("<Esc>", true, false, true),
          "nx",
          false
        )
        vim.schedule(add_sidecar_note)
      end, { desc = "Add note for selection (sidecar)" })
      -- Open the sidecar for the current doc in a split.
      vim.keymap.set("n", "<leader>no", function()
        open_sidecar()
      end, { desc = "Open notes sidecar" })

      -- Toggle auto zen-mode for notes on the fly, and reflect it on the
      -- current buffer immediately if it is a notes markdown file.
      vim.keymap.set("n", "<leader>uz", function()
        vim.g.notes_c64_autozen = not autozen_enabled()
        local on = autozen_enabled()
        vim.notify("Notes auto zen-mode: " .. (on and "ON" or "OFF"))
        if is_notes_markdown(vim.api.nvim_get_current_buf()) then
          local ok, zen = pcall(require, "zen-mode")
          if ok then
            if on then
              open_zen()
            else
              close_zen()
            end
          end
        end
      end, { desc = "Toggle notes auto zen-mode" })
    end,
  },
}
