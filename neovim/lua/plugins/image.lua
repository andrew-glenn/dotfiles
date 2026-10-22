-- Inline image rendering via the Kitty graphics protocol (snacks.image).
--
-- Ghostty implements the protocol fully, but detection breaks inside tmux:
-- snacks identifies the terminal with an XTVERSION query, and tmux answers it
-- itself ("tmux 3.6a") instead of forwarding to Ghostty. The name never matches
-- "ghostty", and the tmux environment entry declares no `supported` field, so
-- snacks concludes the terminal has no graphics support and disables itself.
--
-- snacks' own fallback (querying tmux for #{client_termname}) does not help
-- here: it only runs when tmux's `extended-keys` is on (ours is off, the 3.6
-- default), and Ghostty's terminfo isn't in the system database anyway, so the
-- answer would be "xterm-256color".
--
-- Hence the explicit override, which is checked before any detection logic.
vim.env.SNACKS_GHOSTTY = "true"

return {
  "folke/snacks.nvim",
  opts = {
    image = {
      enabled = true,
      doc = {
        -- render images inline in the buffer rather than only in a float
        inline = true,
        float = true,
      },
    },
  },
}
