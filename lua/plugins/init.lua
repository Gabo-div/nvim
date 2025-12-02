return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = require "configs.conform",
  },
  {
    "nvim-tree/nvim-tree.lua",
    enabled = true,
    opts = require "configs.nvim-tree",
  },
  {
    "akinsho/bufferline.nvim",
    enabled = false,
  },
  {
    "kylef/apiblueprint.vim",
    lazy = false,
  },
  {
    "christoomey/vim-tmux-navigator",
    otps = {},
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  {
    "3rd/image.nvim",
    lazy = false,
    build = false,
    config = function()
      require "configs.image"
    end,
  },
  {
    "mfussenegger/nvim-jdtls",
  },
  {
    "rcarriga/nvim-dap-ui",
    opts = require "configs.nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
      "rcarriga/cmp-dap",
    },
  },
  {
    "iamkarasik/sonarqube.nvim",
    lazy = false,
    config = function()
      require "configs.sonarqube"
    end,
  },
  {
    "andweeb/presence.nvim",
    lazy = false,
    config = function()
      require "configs.presence"
    end,
  },
  {
    "folke/trouble.nvim",
    opts = {},
    cmd = "Trouble",
  },
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
  },
}
