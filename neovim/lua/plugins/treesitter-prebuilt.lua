-- Pin the parser set to what the image prebuilds so nvim never compiles on open.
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
      opts.ensure_installed = vim.deepcopy(prebuilt)
    end,
  },
}
