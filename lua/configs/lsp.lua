local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
  capabilities = capabilities,
})

local mason_bin_dir = vim.fs.joinpath(vim.fn.stdpath "data", "mason", "bin")

local function bun_cmd(bin)
  local mason_bin = vim.fs.joinpath(mason_bin_dir, bin)
  return function(dispatchers, config)
    local cmd = mason_bin
    if (config or {}).root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, "node_modules/.bin", bin)
      if vim.fn.executable(local_cmd) == 1 then
        cmd = local_cmd
      end
    end
    return vim.lsp.rpc.start({ "bun", cmd, "--stdio" }, dispatchers)
  end
end

vim.lsp.config("tailwindcss", { cmd = bun_cmd "tailwindcss-language-server" })
vim.lsp.config("cssls", { cmd = bun_cmd "vscode-css-language-server" })
vim.lsp.config("jsonls", { cmd = bun_cmd "vscode-json-language-server" })
vim.lsp.config("html", { cmd = bun_cmd "vscode-html-language-server" })
vim.lsp.config("eslint", { cmd = bun_cmd "vscode-eslint-language-server" })

vim.lsp.config("intelephense", {
  cmd = { "bun", vim.fs.joinpath(mason_bin_dir, "intelephense"), "--stdio" },
})

vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = { typeCheckingMode = "standard" },
    },
  },
})

vim.lsp.config("sqls", {
  settings = require("configs.sqls").settings(),
})

local servers = {
  "html",
  "cssls",
  "tailwindcss",
  "jsonls",
  "tsc",
  "eslint",
  "lemminx",
  "lua_ls",
  "stylua",
  "gopls",
  "intelephense",
  "sqls",
  "basedpyright",
  "ruff",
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

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("SqlsDbeeSync", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client.name == "sqls" then
      require("configs.sqls").sync_active_connection(client)
    end
  end,
})
