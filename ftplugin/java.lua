local home = os.getenv "HOME"
local jdtls = require "jdtls"

local root_dir = jdtls.setup.find_root { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }

local workspace_folder = home .. "/.local/share/eclipse/" .. vim.fn.fnamemodify(root_dir, ":p:h:t")
local packages_folder = home .. "/.local/share/nvim/mason/packages"

local function java_keymaps()
  -- Allow yourself to run JdtCompile as a Vim command
  vim.cmd "command! -buffer -nargs=? -complete=custom,v:lua.require'jdtls'._complete_compile JdtCompile lua require('jdtls').compile(<f-args>)"
  -- Allow yourself/register to run JdtUpdateConfig as a Vim command
  vim.cmd "command! -buffer JdtUpdateConfig lua require('jdtls').update_project_config()"
  -- Allow yourself/register to run JdtBytecode as a Vim command
  vim.cmd "command! -buffer JdtBytecode lua require('jdtls').javap()"
  -- Allow yourself/register to run JdtShell as a Vim command
  vim.cmd "command! -buffer JdtJshell lua require('jdtls').jshell()"

  -- Set a Vim motion to <Space> + <Shift>J + o to organize imports in normal mode
  vim.keymap.set(
    "n",
    "<leader>Jo",
    "<Cmd> lua require('jdtls').organize_imports()<CR>",
    { desc = "[J]ava [O]rganize Imports" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + v to extract the code under the cursor to a variable
  vim.keymap.set(
    "n",
    "<leader>Jv",
    "<Cmd> lua require('jdtls').extract_variable()<CR>",
    { desc = "[J]ava Extract [V]ariable" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + v to extract the code selected in visual mode to a variable
  vim.keymap.set(
    "v",
    "<leader>Jv",
    "<Esc><Cmd> lua require('jdtls').extract_variable(true)<CR>",
    { desc = "[J]ava Extract [V]ariable" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>C to extract the code under the cursor to a static variable
  vim.keymap.set(
    "n",
    "<leader>Jc",
    "<Cmd> lua require('jdtls').extract_constant()<CR>",
    { desc = "[J]ava Extract [C]onstant" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>C to extract the code selected in visual mode to a static variable
  vim.keymap.set(
    "v",
    "<leader>Jc",
    "<Esc><Cmd> lua require('jdtls').extract_constant(true)<CR>",
    { desc = "[J]ava Extract [C]onstant" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + t to run the test method currently under the cursor
  vim.keymap.set(
    "n",
    "<leader>Jt",
    "<Cmd> lua require('jdtls').test_nearest_method()<CR>",
    { desc = "[J]ava [T]est Method" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + t to run the test method that is currently selected in visual mode
  vim.keymap.set(
    "v",
    "<leader>Jt",
    "<Esc><Cmd> lua require('jdtls').test_nearest_method(true)<CR>",
    { desc = "[J]ava [T]est Method" }
  )
  -- Set a Vim motion to <Space> + <Shift>J + <Shift>T to run an entire test suite (class)
  vim.keymap.set("n", "<leader>JT", "<Cmd> lua require('jdtls').test_class()<CR>", { desc = "[J]ava [T]est Class" })
  -- Set a Vim motion to <Space> + <Shift>J + u to update the project configuration
  vim.keymap.set("n", "<leader>Ju", "<Cmd> JdtUpdateConfig<CR>", { desc = "[J]ava [U]pdate Config" })
end

local on_attach = function(client, bufnr)
  java_keymaps()

  require("jdtls.dap").setup_dap { hotcodereplace = "auto" }
  require("jdtls.dap").setup_dap_main_class_configs()
  require("jdtls.setup").add_commands()

  -- vim.lsp.codelens.refresh()
  --
  -- vim.api.nvim_create_autocmd("BufWritePost", {
  --   pattern = { "*.java" },
  --   callback = function()
  --     local _, _ = pcall(vim.lsp.codelens.refresh)
  --   end,
  -- })
end

local bundles = {
  vim.fn.glob(packages_folder .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true),
}

local java_test_bundles = vim.split(vim.fn.glob(packages_folder .. "/java-test/extension/server/*.jar", 1), "\n")

for _, java_test_jar in ipairs(java_test_bundles) do
  table.insert(bundles, java_test_jar)
end

local capabilities = {
  workspace = {
    configuration = true,
  },
  textDocument = {
    completion = {
      snippetSupport = false,
    },
  },
}

local lsp_capabilities = require("cmp_nvim_lsp").default_capabilities()

for k, v in pairs(lsp_capabilities) do
  capabilities[k] = v
end

local extendedClientCapabilities = jdtls.extendedClientCapabilities
extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

local config = {
  init_options = {
    bundles = bundles,
    -- extendedClientCapabilities = extendedClienCapabilities,
  },
  on_attach = on_attach,
  root_dir = root_dir,
  settings = {
    java = {
      telemetry = { enabled = false },
      autobuild = { enabled = true },
      inlayHints = {
        parameterNames = {
          enabled = "all",
        },
      },
      format = {
        enabled = true,
        insertSpaces = false,
        settings = {
          url = "/home/gabo/code/ensolvers/services/config/formatting/Hyros-Formatter-Preferences.xml",
          profile = "GoogleStyle",
        },
      },
      eclipse = {
        downloadSource = true,
      },
      maven = {
        downloadSources = true,
      },
      signatureHelp = { enabled = true },
      contentProvider = { preferred = "fernflower" },
      completion = {
        favoriteStaticMembers = {
          "org.hamcrest.MatcherAssert.assertThat",
          "org.hamcrest.Matchers.*",
          "org.hamcrest.CoreMatchers.*",
          "org.junit.jupiter.api.Assertions.*",
          "java.util.Objects.requireNonNull",
          "java.util.Objects.requireNonNullElse",
          "org.mockito.Mockito.*",
        },
        filteredTypes = {
          "com.sun.*",
          "io.micrometer.shaded.*",
          "java.awt.*",
          "jdk.*",
          "sun.*",
        },
      },
      sources = {
        organizeImports = {
          starThreshold = 9999,
          staticStarThreshold = 9999,
        },
      },
      codeGeneration = {
        toString = {
          template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}",
        },
        hashCodeEquals = {
          useJava7Objects = true,
        },
        useBlocks = true,
      },
      configuration = {
        updateBuildConfiguration = "interactive",
        runtimes = {
          {
            name = "JavaSE-21",
            path = "/usr/lib/jvm/java-21-openjdk",
          },
        },
      },
    },
  },
  cmd = {
    "java",
    "-Declipse.application=org.eclipse.jdt.ls.core.id1",
    "-Dosgi.bundles.defaultStartLevel=4",
    "-Declipse.product=org.eclipse.jdt.ls.core.product",
    "-Dlog.protocol=true",
    "-Dlog.level=ALL",
    "-Xmx8g",
    "--add-modules=ALL-SYSTEM",
    "--add-opens",
    "java.base/java.util=ALL-UNNAMED",
    "--add-opens",
    "java.base/java.lang=ALL-UNNAMED",
    "-javaagent:" .. packages_folder .. "/jdtls/lombok.jar",
    "-jar",
    vim.fn.glob(packages_folder .. "/jdtls/plugins/org.eclipse.equinox.launcher_*.jar"),
    "-configuration",
    packages_folder .. "/jdtls/config_linux",
    "-data",
    workspace_folder,
  },
}

-- jdtls.start_or_attach(config)
