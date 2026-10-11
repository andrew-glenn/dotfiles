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
  -- Green-on-black phosphor terminal. True black background; a calmer (less
  -- neon) phosphor green for body + chrome. Markdown structure is mostly
  -- differentiated by green BRIGHTNESS tiers + bold/italic, so it reads like a
  -- monochrome terminal — with only a couple of restrained accents (links,
  -- asides) for scanability.
  bg       = "#000000", -- true black
  bg_alt   = "#04100a", -- code block / float bg: barely-lifted black so code
                        -- blocks are distinguishable without greying the page
  bg_h1    = "#07220f", -- H1 heading background wash (cool green)
  bg_h2    = "#05180b", -- H2 heading background wash (cool green)

  -- Lime tiers anchored to the terminal's own green. Body matches the ZSH/
  -- p10k prompt green (Kitty hacker theme color2 #78e038); the bright tier
  -- runs toward color10 #90f050 and a touch beyond so bold/headings pop.
  -- Anchored to "Matrix bright" green (#11FF25). Tiers hold the same cool
  -- green hue; the top tier is lifted toward white-green so bold/headings pop.
  green    = "#11ff25", -- body text — Matrix bright green
  green_hi = "#7dff88", -- bright: headings / strong emphasis (lifted, pops)
  green_md = "#45ff55", -- medium-bright: structure
  green_lo = "#0fb01c", -- dim: punctuation / conceal / borders / muted
  green_dim = "#0c8016", -- dimmest: comments / meta

  -- Restrained accents (the only non-green hues):
  amber    = "#d8a657", -- links / note gutter (the classic "only link has color")
  aside    = "#c98a3c", -- `// ...` personal margin notes (muted amber)
  -- Emphasis accent: cyan for headings / bold / italic, so emphasis reads as a
  -- distinct color against the Matrix-green body (not just brighter green).
  cyan     = "#00e5ff", -- headings / strong / emphasis
  cyan_hi  = "#7bf2ff", -- brightest cyan (H1 / strong)
  cyan_lo  = "#15a3b3", -- dim cyan (lower headings / subtle emphasis)

  -- Note channel: a warm amber/orange family, deliberately NEITHER green nor
  -- cyan, so sidecar annotations / gutter / popover read as their own layer.
  note      = "#ffb454", -- note accent (gutter pipe, popover border/title)
  note_hi   = "#ffd9a0", -- bright note text (annotation fg / popover title)
  note_bg   = "#4a2f0a", -- annotation swipe background (deep amber)
  note_pbg  = "#1c140a", -- popover background (dark warm)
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
  set("Comment",       { fg = C64.green_dim, italic = true })

  -- Generic syntax groups (markdown inline tokens often map through these).
  -- All green tiers; links are the one accent.
  set("Title",         { fg = C64.cyan_hi, bold = true })
  set("Special",       { fg = C64.green_md })
  set("String",        { fg = C64.green })
  set("Identifier",    { fg = C64.green })
  set("Statement",     { fg = C64.green_md, bold = true })
  set("Underlined",    { fg = C64.amber, underline = true })

  -- Treesitter markdown groups. Headings + bold + italic use the CYAN accent
  -- so emphasis reads as a distinct color against the green body. Body text,
  -- code, lists and quotes stay green. Links are amber.
  set("@markup.heading.1.markdown", { fg = C64.cyan_hi, bold = true })
  set("@markup.heading.2.markdown", { fg = C64.cyan, bold = true })
  set("@markup.heading.3.markdown", { fg = C64.cyan })
  set("@markup.heading.4.markdown", { fg = C64.cyan, bold = true })
  set("@markup.heading.5.markdown", { fg = C64.cyan_lo, italic = true })
  set("@markup.heading.6.markdown", { fg = C64.cyan_lo })
  set("@markup.heading",            { fg = C64.cyan, bold = true })
  set("@markup.strong",             { fg = C64.cyan_hi, bold = true })
  set("@markup.italic",             { fg = C64.cyan, italic = true })
  set("@markup.strikethrough",      { fg = C64.green_lo, strikethrough = true })
  set("@markup.raw",                { fg = C64.green_hi, bg = C64.bg_alt })
  set("@markup.raw.block.markdown", { fg = C64.green, bg = C64.bg_alt })
  set("@markup.list",               { fg = C64.green_lo })
  set("@markup.list.checked",       { fg = C64.green_hi })
  set("@markup.list.unchecked",     { fg = C64.green_lo })
  set("@markup.link",               { fg = C64.amber })
  set("@markup.link.label",         { fg = C64.amber, bold = true })
  set("@markup.link.url",           { fg = C64.green_dim, underline = true })
  set("@markup.quote",              { fg = C64.green_lo, italic = true })
  -- Treesitter sometimes routes code fences / punctuation through these:
  set("@label.markdown",            { fg = C64.green_md })
  set("@punctuation.special.markdown", { fg = C64.green_lo })

  -- render-markdown.nvim surfaces: tint each heading level + its background
  -- wash to match the treesitter colors, so rendered mode and raw mode agree.
  set("RenderMarkdownH1",     { fg = C64.cyan_hi, bold = true })
  set("RenderMarkdownH2",     { fg = C64.cyan, bold = true })
  set("RenderMarkdownH3",     { fg = C64.cyan })
  set("RenderMarkdownH4",     { fg = C64.cyan, bold = true })
  set("RenderMarkdownH5",     { fg = C64.cyan_lo, italic = true })
  set("RenderMarkdownH6",     { fg = C64.cyan_lo })
  set("RenderMarkdownH1Bg",   { fg = C64.cyan_hi, bg = C64.bg_h1, bold = true })
  set("RenderMarkdownH2Bg",   { fg = C64.cyan, bg = C64.bg_h2, bold = true })
  set("RenderMarkdownH3Bg",   { fg = C64.cyan, bg = C64.bg_alt })
  set("RenderMarkdownH4Bg",   { fg = C64.cyan, bg = C64.bg_alt })
  set("RenderMarkdownCode",        { bg = C64.bg_alt })
  set("RenderMarkdownCodeInline",  { fg = C64.green_hi, bg = C64.bg_alt })
  set("RenderMarkdownBullet", { fg = C64.green_lo })
  set("RenderMarkdownDash",   { fg = C64.green_lo })
  set("RenderMarkdownQuote",  { fg = C64.green_lo })
  set("RenderMarkdownLink",   { fg = C64.amber })
  set("RenderMarkdownChecked",   { fg = C64.green_hi })
  set("RenderMarkdownUnchecked", { fg = C64.green_lo })
  set("RenderMarkdownTableHead", { fg = C64.green_md })
  set("RenderMarkdownTableRow",  { fg = C64.green })

  -- Personal `// ...` margin notes (see enter_c64 for the syntax match).
  set("NotesAside", { fg = C64.aside, italic = true })

  -- Note channel (warm amber — NOT green, NOT cyan) so annotations read as a
  -- distinct layer. Annotation = highlighter swipe (deep amber bg, bright warm
  -- text); gutter pipe, popover border/title all share the amber accent.
  set("NotesAnnotation", { bg = C64.note_bg, fg = C64.note_hi, bold = true })
  set("NotesSign", { fg = C64.note }) -- gutter pipe marking an annotated line
  set("NotesPopover",       { bg = C64.note_pbg, fg = C64.note_hi })
  set("NotesPopoverBorder", { bg = C64.note_pbg, fg = C64.note })
  set("NotesPopoverTitle",  { bg = C64.note_pbg, fg = C64.note_hi, bold = true })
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
-- Set while a notes popover/overlay float is on screen, so transient window
-- focus changes don't trip the "left notes -> restore theme" teardown.
local notes_overlay_active = false

-- Forward declaration: defined with the annotation subsystem below, but called
-- here so opening a notes doc rebuilds its highlight anchors from the sidecar.
local refresh_note_anchors

local function enter_c64()
  if not saved_colorscheme then
    saved_colorscheme = vim.g.colors_name
  end
  apply_c64()
  add_aside_syntax()
  vim.opt_local.cursorline = true
  vim.opt_local.spell = true
  vim.opt_local.conceallevel = 2
  if refresh_note_anchors then
    refresh_note_anchors(0)
  end
  open_zen()
end

local function leave_c64()
  -- Don't tear down while a notes float (popover/list) is up: those steal
  -- focus briefly and would otherwise restore the original theme mid-read.
  if notes_overlay_active then
    return
  end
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
  local spos = vim.fn.getpos("'<") -- {bufnum, lnum, col, off}
  local epos = vim.fn.getpos("'>")
  local srow, scol = spos[2], spos[3]
  local erow, ecol = epos[2], epos[3]
  if srow == 0 or erow == 0 then
    return nil
  end
  -- Normalize so start precedes end.
  if srow > erow or (srow == erow and scol > ecol) then
    srow, scol, erow, ecol = erow, ecol, srow, scol
  end
  local lines = vim.api.nvim_buf_get_lines(0, srow - 1, erow, false)
  -- Clamp end col to the line length (handles linewise/$ selections).
  local lastlen = #(lines[#lines] or "")
  if ecol > lastlen + 1 then
    ecol = lastlen + 1
  end
  return {
    srow = srow,
    scol = scol, -- 1-based byte col of first selected char
    erow = erow,
    ecol = ecol, -- 1-based byte col of last selected char (inclusive)
    lines = lines,
  }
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

    -- Precise, machine-readable anchor (invisible in rendered markdown).
    -- Format: row,col-row,col  (1-based, end col inclusive).
    local anchor = string.format(
      "<!-- anchor: %d,%d-%d,%d -->",
      sel.srow, sel.scol, sel.erow, sel.ecol
    )

    push("## " .. range .. "  ·  " .. stamp)
    push(anchor)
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
    -- Light up the new span immediately.
    if refresh_note_anchors then
      refresh_note_anchors(0)
    end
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

-- ---------------------------------------------------------------------------
-- Annotation subsystem: parse the sidecar, mark spans with extmarks, and
-- surface note content in an on-demand popover. Jump + list round it out.
-- ---------------------------------------------------------------------------

local ns = vim.api.nvim_create_namespace("notes_c64_annotations")
-- Per-buffer cache of parsed notes, keyed by bufnr: list of
--   { srow, scol, erow, ecol, range, stamp, quote={..}, body={..}, mark_id }
local buf_notes = {}

-- Parse a sidecar file into a list of note tables. Tolerant of entries that
-- predate the precise anchor (falls back to the L<a>-<b> line range).
local function parse_sidecar(side)
  if vim.fn.filereadable(side) == 0 then
    return {}
  end
  local lines = vim.fn.readfile(side)
  local notes, cur = {}, nil
  local function flush()
    if cur then
      notes[#notes + 1] = cur
      cur = nil
    end
  end
  for _, line in ipairs(lines) do
    local range = line:match("^##%s+(.-)%s+·")
    if range then
      flush()
      cur = { range = range, stamp = line:match("·%s+(.+)%s*$"), quote = {}, body = {} }
      -- default line range from the "L3-4" header
      local a, b = range:match("^L(%d+)%-?(%d*)")
      if a then
        cur.srow = tonumber(a)
        cur.erow = tonumber(b ~= "" and b or a)
        cur.scol, cur.ecol = 1, -1 -- whole-line fallback
      end
    elseif cur then
      local ar, ac, br, bc = line:match("^<!%-%- anchor:%s*(%d+),(%d+)%-(%d+),(%d+)%s*%-%->")
      if ar then
        cur.srow, cur.scol = tonumber(ar), tonumber(ac)
        cur.erow, cur.ecol = tonumber(br), tonumber(bc)
      elseif line:match("^>%s?") then
        cur.quote[#cur.quote + 1] = line:gsub("^>%s?", "")
      elseif line ~= "" then
        cur.body[#cur.body + 1] = line
      end
    end
  end
  flush()
  return notes
end

-- Rebuild extmark highlights for a doc buffer from its sidecar.
refresh_note_anchors = function(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local doc = vim.api.nvim_buf_get_name(buf)
  if doc == "" then
    return
  end
  local notes = parse_sidecar(sidecar_path(doc))
  vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  local nlines = vim.api.nvim_buf_line_count(buf)
  for _, n in ipairs(notes) do
    if n.srow and n.srow >= 1 and n.srow <= nlines then
      local erow = math.min(n.erow or n.srow, nlines)
      local srow0, erow0 = n.srow - 1, erow - 1
      local srcline = vim.api.nvim_buf_get_lines(buf, srow0, srow0 + 1, false)[1] or ""
      local endline = vim.api.nvim_buf_get_lines(buf, erow0, erow0 + 1, false)[1] or ""
      local scol0 = (n.scol and n.scol > 0) and math.min(n.scol - 1, #srcline) or 0
      local ecol0 = (n.ecol and n.ecol > 0) and math.min(n.ecol, #endline) or #endline
      local ok, id = pcall(vim.api.nvim_buf_set_extmark, buf, ns, srow0, scol0, {
        end_row = erow0,
        end_col = ecol0,
        hl_group = "NotesAnnotation",
        hl_mode = "combine",
        -- Subtle gutter indicator: a colored pipe on the note's start line.
        sign_text = "▍",
        sign_hl_group = "NotesSign",
        priority = 200,
      })
      if ok then
        n.mark_id = id
      end
    end
  end
  buf_notes[buf] = notes
end

-- Notes whose range covers a given 1-based line (uses live extmark positions
-- when available so in-session edits are respected).
local function notes_at_line(buf, lnum)
  local hits = {}
  for _, n in ipairs(buf_notes[buf] or {}) do
    local srow, erow = n.srow, n.erow or n.srow
    if n.mark_id then
      local pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, n.mark_id, { details = true })
      if pos and pos[1] then
        srow = pos[1] + 1
        erow = (pos[3] and pos[3].end_row or pos[1]) + 1
      end
    end
    if srow and lnum >= srow and lnum <= erow then
      hits[#hits + 1] = n
    end
  end
  return hits
end

-- Build the float's text lines from one or more notes at the cursor.
local function popover_lines(notes)
  local out = {}
  for i, n in ipairs(notes) do
    if i > 1 then
      out[#out + 1] = "─────────────"
    end
    out[#out + 1] = "▍ " .. (n.range or "?") .. "  ·  " .. (n.stamp or "")
    for _, q in ipairs(n.quote) do
      out[#out + 1] = "│ " .. q
    end
    if #n.quote > 0 then
      out[#out + 1] = ""
    end
    for _, b in ipairs(n.body) do
      out[#out + 1] = b
    end
  end
  return out
end

-- Show the popover for notes covering the cursor line.
local function show_popover()
  local buf = vim.api.nvim_get_current_buf()
  local lnum = vim.api.nvim_win_get_cursor(0)[1]
  local hits = notes_at_line(buf, lnum)
  if #hits == 0 then
    vim.notify("No note on this line.", vim.log.levels.INFO)
    return
  end
  local lines = popover_lines(hits)
  local width = 0
  for _, l in ipairs(lines) do
    width = math.max(width, vim.fn.strdisplaywidth(l))
  end
  width = math.min(math.max(width + 2, 20), 80)

  local pbuf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(pbuf, 0, -1, false, lines)
  -- Deliberately NOT markdown filetype: that triggers render-markdown/zen
  -- machinery and, in practice, a colorscheme reset. Plain scratch is enough;
  -- we colorize the float ourselves via winhighlight.
  vim.bo[pbuf].modifiable = false
  vim.bo[pbuf].buftype = "nofile"

  -- Guard: a notes float is now on screen. Clear it when the float closes.
  notes_overlay_active = true

  local win = vim.api.nvim_open_win(pbuf, false, {
    relative = "cursor",
    row = 1,
    col = 0,
    width = width,
    height = math.min(#lines, 16),
    style = "minimal",
    border = "rounded",
    title = " note ",
    title_pos = "center",
  })
  vim.wo[win].winhighlight =
    "Normal:NotesPopover,FloatBorder:NotesPopoverBorder,FloatTitle:NotesPopoverTitle"
  vim.wo[win].wrap = true

  -- Keys we temporarily override in the DOC buffer to close the popover, so
  -- q/<Esc> work even though focus stays in the doc (glance mode). We restore
  -- any prior buffer-local mappings on dismiss.
  local docbuf = buf
  local override_keys = { "q", "<Esc>" }
  local saved_maps = {}
  for _, k in ipairs(override_keys) do
    saved_maps[k] = vim.fn.maparg(k, "n", false, true)
  end

  local closed = false
  local function dismiss()
    if closed then
      return
    end
    closed = true
    notes_overlay_active = false
    -- Restore the doc buffer's original q/<Esc> mappings.
    for _, k in ipairs(override_keys) do
      pcall(vim.keymap.del, "n", k, { buffer = docbuf })
      local m = saved_maps[k]
      if m and m.rhs then
        vim.fn.mapset("n", false, m)
      end
    end
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  -- q and <Esc> close the popover, bound both in the doc (for glance mode) and
  -- on the popover buffer (if the user focuses it).
  for _, k in ipairs(override_keys) do
    vim.keymap.set("n", k, dismiss, { buffer = docbuf, nowait = true, silent = true })
    vim.keymap.set("n", k, dismiss, { buffer = pbuf, nowait = true, silent = true })
  end

  -- Dismiss on the next cursor move in the DOC or buffer leave. Deferred one
  -- tick so the cursor move that *opened* the popover doesn't instantly close
  -- it. Moving/scrolling inside the popover itself does not dismiss.
  vim.schedule(function()
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
      once = true,
      callback = function()
        if vim.api.nvim_get_current_win() ~= win then
          dismiss()
        end
      end,
    })
  end)
end

-- Jump to the next/prev annotated range relative to the cursor.
local function jump_note(dir)
  local buf = vim.api.nvim_get_current_buf()
  local cur = vim.api.nvim_win_get_cursor(0)[1]
  local rows = {}
  for _, n in ipairs(buf_notes[buf] or {}) do
    local srow = n.srow
    if n.mark_id then
      local pos = vim.api.nvim_buf_get_extmark_by_id(buf, ns, n.mark_id, {})
      if pos and pos[1] then
        srow = pos[1] + 1
      end
    end
    if srow then
      rows[#rows + 1] = srow
    end
  end
  table.sort(rows)
  local target
  if dir > 0 then
    for _, r in ipairs(rows) do
      if r > cur then
        target = r
        break
      end
    end
    target = target or rows[1] -- wrap
  else
    for i = #rows, 1, -1 do
      if rows[i] < cur then
        target = rows[i]
        break
      end
    end
    target = target or rows[#rows] -- wrap
  end
  if target then
    vim.api.nvim_win_set_cursor(0, { target, 0 })
    vim.cmd("normal! zz")
  else
    vim.notify("No notes to jump to.", vim.log.levels.INFO)
  end
end

-- List all notes for the current doc in the snacks picker; Enter jumps.
local function list_notes()
  local buf = vim.api.nvim_get_current_buf()
  local notes = buf_notes[buf] or {}
  if #notes == 0 then
    vim.notify("No notes for this doc.", vim.log.levels.INFO)
    return
  end
  local doc = vim.api.nvim_buf_get_name(buf)
  -- Build picker items. snacks expects each item to carry `text` (what is
  -- searched/shown) plus optional `file`/`pos` for jumping. `pos` is {row,col}.
  local items = {}
  for i, n in ipairs(notes) do
    local preview = (n.body[1] or ""):sub(1, 60)
    local lnum = n.srow or 1
    if n.mark_id then
      local p = vim.api.nvim_buf_get_extmark_by_id(buf, ns, n.mark_id, {})
      if p and p[1] then
        lnum = p[1] + 1
      end
    end
    items[#items + 1] = {
      idx = i,
      text = (n.range or "?") .. "  " .. preview,
      file = doc,
      pos = { lnum, (n.scol and n.scol > 0) and n.scol - 1 or 0 },
      lnum = lnum,
    }
  end

  local ok, snacks = pcall(require, "snacks")
  if ok and snacks.picker then
    snacks.picker.pick({
      source = "notes",
      title = "Notes in this doc",
      items = items,
      -- Format must return a list of {text, hlgroup} segments, not the item.
      format = function(item)
        return { { item.text or "", "SnacksPickerLabel" } }
      end,
      -- confirm gets (picker, item); jump then close.
      confirm = function(picker, item)
        picker:close()
        if item and item.lnum then
          vim.schedule(function()
            vim.api.nvim_win_set_cursor(0, { item.lnum, 0 })
            vim.cmd("normal! zz")
          end)
        end
      end,
    })
  else
    -- Fallback: quickfix list.
    local qf = {}
    for _, it in ipairs(items) do
      qf[#qf + 1] = { bufnr = buf, lnum = it.lnum, text = it.text }
    end
    vim.fn.setqflist(qf, "r")
    vim.cmd("copen")
  end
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
      -- Popover: surface the note(s) covering the cursor line.
      vim.keymap.set("n", "<leader>np", function()
        show_popover()
      end, { desc = "Peek note popover" })
      -- Jump between annotated ranges.
      vim.keymap.set("n", "]n", function()
        jump_note(1)
      end, { desc = "Next note" })
      vim.keymap.set("n", "[n", function()
        jump_note(-1)
      end, { desc = "Prev note" })
      -- List all notes for this doc (snacks picker); Enter jumps.
      vim.keymap.set("n", "<leader>nl", function()
        list_notes()
      end, { desc = "List notes in doc" })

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
