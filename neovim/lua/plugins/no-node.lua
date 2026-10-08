-- Strip Node-only LSP/format/lint tooling; the session container has no node.
local drop_mason = {
  ["markdownlint-cli2"] = true,
  ["markdown-toc"] = true,
  ["prettier"] = true,
}

return {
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

  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(pkg)
        return not drop_mason[pkg]
      end, opts.ensure_installed or {})
    end,
  },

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
