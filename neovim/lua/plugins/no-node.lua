-- Strip Node.js-based LSP/format/lint tooling pulled in by LazyVim lang extras.
--
-- The session container ships no `node`/`npm` (removed from the image to avoid
-- the on-demand treesitter-parser compile + dangling node toolchain). Several
-- LazyVim extras otherwise expect Node-only tools that can never run here and
-- just fail silently (or noisily) at runtime. This spec removes them so nvim
-- stays quiet and fast:
--
--   * Python  -> pyright is Node-only; we switch to basedpyright instead. The
--                actual LSP swap happens via `vim.g.lazyvim_python_lsp` in
--                config/options.lua (read at extra load time). Here we only
--                mark basedpyright `mason = false` so mason-lspconfig does not
--                try to download it: it is pip-installed into the image and the
--                `basedpyright-langserver` binary is already on $PATH.
--   * YAML    -> yaml-language-server (yamlls) is Node-only and not worth
--                keeping Node for. Disabled entirely below. The treesitter
--                `yaml` parser is prebaked into the image, so syntax
--                highlighting still works; only the schema-aware LSP is gone.
--   * Markdown-> markdownlint-cli2, markdown-toc and prettier are all Node
--                tools. Dropped from mason, conform (formatters) and nvim-lint
--                below. marksman (the markdown LSP) is a Go binary baked into
--                the image and is kept, but also marked `mason = false` so it
--                is used straight from $PATH with no mason download attempt.
--
-- Why `mason = false` matters: LazyVim's LSP core auto-populates
-- mason-lspconfig's `ensure_installed` from every enabled server that exists in
-- mason's registry, so at runtime mason would try to network-install
-- basedpyright/marksman. The session container has no outbound network on a
-- cold start, so that attempt just hangs/fails silently. Pointing lspconfig at
-- the already-on-$PATH binaries instead keeps startup fast and offline-safe.
--
-- Everything is written defensively so it is a no-op when the upstream extra
-- is not loaded and never errors when the tools are simply absent.

-- Node packages we never want mason to try to install. mason.nvim declares
-- `opts_extend = { "ensure_installed" }`, so extras *append* to this list and
-- a plain override cannot remove entries — we filter the merged list instead.
local drop_mason = {
  ["markdownlint-cli2"] = true,
  ["markdown-toc"] = true,
  ["prettier"] = true,
}

return {
  -- LSP server wiring:
  --   * yamlls: disable the Node-only server entirely. enabled = false makes
  --     LazyVim's LSP core add it to mason's exclude list (never installed) and
  --     skip enabling it, without erroring if yaml.lua never loads.
  --   * basedpyright / marksman: keep enabled, but mason = false so they are
  --     resolved from $PATH (pip / baked Go binary) rather than network-pulled
  --     by mason-lspconfig on first start.
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = { enabled = false },
        basedpyright = { mason = false },
        marksman = { mason = false },
      },
    },
  },

  -- Drop the Node-based markdown tools from mason's install list.
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(pkg)
        return not drop_mason[pkg]
      end, opts.ensure_installed or {})
    end,
  },

  -- Remove the Node markdown formatters from conform so it does not advertise
  -- (and fail to run) prettier / markdownlint-cli2 / markdown-toc on save.
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = function(_, opts)
      opts.formatters_by_ft = opts.formatters_by_ft or {}
      for _, ft in ipairs({ "markdown", "markdown.mdx" }) do
        opts.formatters_by_ft[ft] = nil
      end
    end,
  },

  -- Remove the markdownlint-cli2 linter mapping from nvim-lint.
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      if opts.linters_by_ft then
        opts.linters_by_ft.markdown = nil
      end
    end,
  },
}
