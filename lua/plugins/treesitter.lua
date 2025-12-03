return {
  "nvim-treesitter/nvim-treesitter",
  lazy = false,
  event = { "BufReadPre", "BufNewFile" },
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter.configs").setup {
      highlight = {
        enable = true,
      },
      indent = { enable = true },
      autotag = { enable = true },
      auto_install = true,
    }
  end,
}
