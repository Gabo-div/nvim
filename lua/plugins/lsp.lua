return {
  {
    "mason-org/mason.nvim",
    opts = {},
  },
  {
    "rcarriga/nvim-dap-ui",
    opts = {
      layouts = {
        {
          elements = {
            {
              id = "scopes",
              size = 0.25,
            },
            {
              id = "breakpoints",
              size = 0.25,
            },
            {
              id = "stacks",
              size = 0.25,
            },
            {
              id = "watches",
              size = 0.25,
            },
          },
          position = "left",
          size = 40,
        },
        {
          elements = {
            {
              id = "repl",
              size = 0.5,
            },
            {
              id = "console",
              size = 0.5,
            },
          },
          position = "bottom",
          size = 20,
        },
      },
    },
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
      "rcarriga/cmp-dap",
    },
  },
  {
    "mfussenegger/nvim-jdtls",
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
        "clangd",
        "gopls",
        "sqls",
        "intelephense",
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

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            diagnostics = {
              globals = { "vim" },
            },
          },
        },
      })

      vim.lsp.config("intelephense", {
        settings = {
          intelephense = {
            stubs = {
              "bcmath",
              "bz2",
              "calendar",
              "Core",
              "curl",
              "date",
              "dom",
              "ds",
              "enchant",
              "fileinfo",
              "filter",
              "gd",
              "gettext",
              "hash",
              "iconv",
              "imap",
              "intl",
              "json",
              "ldap",
              "libxml",
              "mbstring",
              "mcrypt",
              "mysql",
              "mysqli",
              "password",
              "pcntl",
              "pcre",
              "PDO",
              "pdo_mysql",
              "Phar",
              "readline",
              "recode",
              "Reflection",
              "session",
              "SimpleXML",
              "snmp",
              "soap",
              "sockets",
              "standard",
              "tidy",
              "tokenizer",
              "wddx",
              "xml",
              "xmlreader",
              "xmlrpc",
              "xmlwriter",
              "xsl",
              "zip",
              "zlib",
              "wordpress",
              "woocommerce",
              "acf-pro",
            },
            files = {
              maxSize = 5000000,
            },
          },
        },
      })

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspDiagnostics", { clear = true }),
        callback = configure_diagnostics,
      })
    end,
  },
  {
    "windwp/nvim-ts-autotag",
    lazy = false,
    config = function()
      require("nvim-ts-autotag").setup {
        opts = {
          enable_close = true, -- Auto close tags
          enable_rename = true, -- Auto rename pairs of tags
          enable_close_on_slash = false, -- Auto close on trailing </
        },
      }
    end,
  },
}
