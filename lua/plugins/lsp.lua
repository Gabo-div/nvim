return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "mfussenegger/nvim-jdtls",
  },
  {
    "rcarriga/nvim-dap-ui",
    opts = {},
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
      "rcarriga/cmp-dap",
    },
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      local servers = {
        "html",
        "cssls",
        "tailwindcss",
        "jsonls",
        "ts_ls",
        "eslint",
        "lemminx",
        "lua_ls",
        "stylua",
        "jdtls",
        "clangd",
        "gopls",
      }

      vim.lsp.enable(servers)

      local severity_icons = {
        [vim.diagnostic.severity.ERROR] = "",
        [vim.diagnostic.severity.WARN] = "",
        [vim.diagnostic.severity.INFO] = "",
        [vim.diagnostic.severity.HINT] = "💡",
      }

      local function custom_format(diagnostic)
        local icon = severity_icons[diagnostic.severity] or ""
        local source = diagnostic.source or "LSP"
        return string.format(" %s [%s] %s", icon, source, diagnostic.message)
      end

      local function configure_diagnostics()
        vim.diagnostic.config {
          virtual_text = {
            format = custom_format,
            virtual_text = true,
            signs = true,
            underline = true,
            update_in_insert = false,
            severity_sort = true,
          },
        }
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspDiagnostics", { clear = true }),
        callback = configure_diagnostics,
      })
    end,
  },
}
