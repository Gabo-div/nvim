return {
  {
    "mason-org/mason.nvim",
    opts = {}
  },
  {
    "neovim/nvim-lspconfig",
    config = function ()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

  vim.lsp.config('*', {
    capabilities = capabilities
      })

      vim.lsp.enable({"lua_ls", "stylua"})

    end
  }
}
