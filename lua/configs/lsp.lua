local capabilities = require("cmp_nvim_lsp").default_capabilities()

vim.lsp.config("*", {
  capabilities = capabilities,
})

vim.lsp.config("ts7", {
  capabilities = {
    workspace = {
      didChangeConfiguration = { dynamicRegistration = true },
    },
  },
  cmd = function(dispatchers, config)
    local cmd = "tsc"
    if (config or {}).root_dir then
      local pkg_json = vim.fs.joinpath(config.root_dir, "node_modules/typescript/package.json")
      local ok, lines = pcall(vim.fn.readfile, pkg_json)
      if ok and lines and #lines > 0 then
        local decoded_ok, pkg = pcall(vim.json.decode, table.concat(lines, "\n"))
        local major = decoded_ok and pkg.version and tonumber(pkg.version:match "^(%d+)")
        if major and major >= 7 then
          local local_cmd = vim.fs.joinpath(config.root_dir, "node_modules/.bin/tsc")
          if vim.fn.executable(local_cmd) == 1 then
            cmd = local_cmd
          end
        end
      end
    end
    return vim.lsp.rpc.start({ cmd, "--lsp", "--stdio" }, dispatchers)
  end,
  filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
  root_dir = function(bufnr, on_dir)
    local root_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
    root_markers = vim.fn.has "nvim-0.11.3" == 1 and { root_markers, { ".git" } }
      or vim.list_extend(root_markers, { ".git" })
    on_dir(vim.fs.root(bufnr, root_markers) or vim.fn.getcwd())
  end,
  settings = {
    typescript = {
      inlayHints = {
        parameterNames = { enabled = "literals", suppressWhenArgumentMatchesName = true },
        parameterTypes = { enabled = true },
        variableTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        enumMemberValues = { enabled = true },
      },
    },
  },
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

vim.lsp.config("sqls", {
  settings = require("configs.sqls").settings(),
})

local servers = {
  "html",
  "cssls",
  "tailwindcss",
  "jsonls",
  "ts7",
  "eslint",
  "lemminx",
  "lua_ls",
  "stylua",
  "gopls",
  "intelephense",
  "sqls",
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
