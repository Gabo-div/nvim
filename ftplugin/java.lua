local home = os.getenv "HOME"
local jdtls = require "jdtls"

local root_markers = { "gradlew", "mvnw", ".git" }
local root_dir = require("jdtls.setup").find_root(root_markers)

local workspace_folder = home .. "/.local/share/eclipse/" .. vim.fn.fnamemodify(root_dir, ":p:h:t")
local packages_folder = home .. "/.local/share/nvim/mason/packages"

function nnoremap(rhs, lhs, bufopts, desc)
  bufopts.desc = desc
  vim.keymap.set("n", rhs, lhs, bufopts)
end

local on_attach = function(client, bufnr)
  jdtls.setup_dap { hotcodereplace = "auto" }

  local bufopts = { noremap = true, silent = true, buffer = bufnr }
  nnoremap("gD", vim.lsp.buf.declaration, bufopts, "Go to declaration")
  nnoremap("gd", vim.lsp.buf.definition, bufopts, "Go to definition")
  nnoremap("gi", vim.lsp.buf.implementation, bufopts, "Go to implementation")
  nnoremap("K", vim.lsp.buf.hover, bufopts, "Hover text")
  nnoremap("<C-k>", vim.lsp.buf.signature_help, bufopts, "Show signature")
  nnoremap("<space>wa", vim.lsp.buf.add_workspace_folder, bufopts, "Add workspace folder")
  nnoremap("<space>wr", vim.lsp.buf.remove_workspace_folder, bufopts, "Remove workspace folder")
  nnoremap("<space>wl", function()
    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
  end, bufopts, "List workspace folders")
  nnoremap("<space>D", vim.lsp.buf.type_definition, bufopts, "Go to type definition")
  nnoremap("<space>rn", vim.lsp.buf.rename, bufopts, "Rename")
  nnoremap("<space>ca", vim.lsp.buf.code_action, bufopts, "Code actions")
  vim.keymap.set(
    "v",
    "<space>ca",
    "<ESC><CMD>lua vim.lsp.buf.range_code_action()<CR>",
    { noremap = true, silent = true, buffer = bufnr, desc = "Code actions" }
  )
  nnoremap("<space>f", function()
    vim.lsp.buf.format { async = true }
  end, bufopts, "Format file")

  -- Java extensions provided by jdtls
  nnoremap("<C-o>", jdtls.organize_imports, bufopts, "Organize imports")
  nnoremap("<space>ev", jdtls.extract_variable, bufopts, "Extract variable")
  nnoremap("<space>ec", jdtls.extract_constant, bufopts, "Extract constant")
  vim.keymap.set(
    "v",
    "<space>em",
    [[<ESC><CMD>lua require('jdtls').extract_method(true)<CR>]],
    { noremap = true, silent = true, buffer = bufnr, desc = "Extract method" }
  )
end

local bundles = {
  vim.fn.glob(packages_folder .. "/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar", true),
}

local java_test_bundles = vim.split(vim.fn.glob(packages_folder .. "/java-test/extension/server/*.jar", 1), "\n")
local excluded = {
  "com.microsoft.java.test.runner-jar-with-dependencies.jar",
  "jacocoagent.jar",
}

for _, java_test_jar in ipairs(java_test_bundles) do
  local fname = vim.fn.fnamemodify(java_test_jar, ":t")
  if not vim.tbl_contains(excluded, fname) then
    table.insert(bundles, java_test_jar)
  end
end

local config = {
  init_options = {
    bundles = bundles,
  },
  flags = {
    debounce_text_changes = 80,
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
          profile = "Hyros",
        },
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
    "-Xmx4g",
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

jdtls.start_or_attach(config)

local key_map = function(mode, key, result, desc)
  vim.api.nvim_set_keymap(mode, key, result, { desc = desc, noremap = true, silent = true })
end

local function get_test_runner(test_name, debug, module_id)
  local module_param = ""
  if module_id then
    module_param = " -pl " .. module_id .. " -am "
  end

  local debug_param = ""
  if debug then
    debug_param = " -Dmaven.surefire.debug "
  end

  return "mvn test" .. module_param .. debug_param .. ' -Dtest="' .. test_name .. '"'
end

local function run_java_test_method(debug)
  local utils = require "utils" -- Asegúrate de que este 'utils' apunte a tu nuevo archivo
  local method_name = utils.get_current_full_method_name "\\#"
  vim.cmd("term " .. get_test_runner(method_name, debug))
end

local function run_java_test_class(debug)
  local utils = require "utils" -- Asegúrate de que este 'utils' apunte a tu nuevo archivo
  local class_name = utils.get_current_full_class_name()
  vim.cmd("term " .. get_test_runner(class_name, debug))
end

local function get_spring_boot_runner(profile, debug)
  local profile_param = ""
  if profile then
    profile_param = " -Dspring-boot.run.profiles=" .. profile .. " "
  end

  return "mvn spring-boot:run " .. profile_param
end

local function run_spring_boot(debug)
  vim.cmd("term " .. get_spring_boot_runner(method_name, debug))
end

vim.keymap.set("n", "<leader>jtm", function()
  run_java_test_method()
end, { desc = "run test method" })

vim.keymap.set("n", "<leader>jtc", function()
  run_java_test_class()
end, { desc = "run test class" })

vim.keymap.set("n", "<leader>jTM", function()
  jdtls.test_nearest_method()
end, { desc = "run test metod debug" })

vim.keymap.set("n", "<leader>jTC", function()
  jdtls.test_class()
end, { desc = "run test class debug" })

vim.keymap.set("n", "<leader>js", function()
  run_spring_boot()
end, { desc = "start spring boot" })

vim.keymap.set("n", "<leader>jd", function()
  run_spring_boot(true)
end, { desc = "start spring boot debug" })

key_map("n", "<leader>jb", ':lua require"dap".toggle_breakpoint()<CR>', "toggle breakpoint")

-- key_map(
--   "n",
--   "<leader>jbc",
--   ':lua require"dap".set_breakpoint(vim.fn.input("Condition: "))<CR>',
--   "set conditional endpoint"
-- )

-- key_map(
--   "n",
--   "<leader>jdbl",
--   ':lua require"dap".set_breakpoint(nil, nil, vim.fn.input("Log: "))<CR>',
--   "set log breakpoint?"
-- )

-- key_map("n", "<leader>jr", ':lua require"dap".repl.open()<CR>', "open repl")
--

local dap = require "dap"

function string.starts(String, Start)
  return string.sub(String, 1, string.len(Start)) == Start
end

vim.keymap.set("n", "<leader>jc", function()
  print(dap.status())
  if string.starts(dap.status(), "Running") or string.starts(dap.status(), "Stopped at line") then
    dap.continue()
  end
end, { desc = "debug continue" })
key_map("n", "<leader>jo", ':lua require"dap".step_over()<CR>', "debug step over")
key_map("n", "<leader>ji", ':lua require"dap".step_into()<CR>', "debug step into")
key_map("n", "<leader>jo", ':lua require"dap".step_out()<CR>', "debug step out")
--
vim.api.nvim_set_hl(0, "blue", { fg = "blue" })
vim.api.nvim_set_hl(0, "DapBreakpoint", { bg = "blue" })

vim.api.nvim_set_hl(0, "green", { fg = "#9ece6a" })
vim.api.nvim_set_hl(0, "yellow", { fg = "#FFFF00" })
vim.api.nvim_set_hl(0, "orange", { fg = "#f09000" })

vim.fn.sign_define("DapBreakpoint", { text = "󰯯 ", texthl = "Error", linehl = "Error", numhl = "Error" })

vim.fn.sign_define(
  "DapBreakpointCondition",
  { text = " ", texthl = "blue", linehl = "blue", numhl = "DapBreakpoint" }
)
vim.fn.sign_define("DapLogPoint", { text = "󰰍 ", texthl = "yellow", linehl = "yellow", numhl = "DapBreakpoint" })

vim.fn.sign_define("DapStopped", {
  text = " ",
  texthl = "LspSignatureActiveParameter",
  linehl = "LspSignatureActiveParameter",
  numhl = "LspSignatureActiveParameter",
})

vim.fn.sign_define(
  "DapBreakpointRejected",
  { text = " ", texthl = "orange", linehl = "orange", numhl = "DapBreakpoint" }
)
