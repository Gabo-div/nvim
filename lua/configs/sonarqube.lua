local home = os.getenv "HOME"
local packages_folder = home .. "/.local/share/nvim/mason/packages"
local extension_path = packages_folder .. "/sonarlint-language-server/extension"

require("sonarqube").setup {
  lsp = {
    cmd = {
      "java",
      "-jar",
      extension_path .. "/server/sonarlint-ls.jar",
      "-stdio",
      "-analyzers",
      extension_path .. "/analyzers/sonargo.jar",
      extension_path .. "/analyzers/sonarhtml.jar",
      extension_path .. "/analyzers/sonariac.jar",
      extension_path .. "/analyzers/sonarjava.jar",
      extension_path .. "/analyzers/sonarjavasymbolicexecution.jar",
      extension_path .. "/analyzers/sonarjs.jar",
      extension_path .. "/analyzers/sonarphp.jar",
      extension_path .. "/analyzers/sonarpython.jar",
      extension_path .. "/analyzers/sonartext.jar",
      extension_path .. "/analyzers/sonarxml.jar",
    },
  },
  csharp = {
    enabled = false,
    omnisharpDirectory = extension_path .. "/omnisharp",
    csharpOssPath = extension_path .. "/analyzers/sonarcsharp.jar",
    csharpEnterprisePath = extension_path .. "/analyzers/csharpenterprise.jar",
  },
  go = {
    enabled = false,
  },
  html = {
    enabled = false,
  },
  iac = {
    -- Docker analysis only works on 'Dockerfile'
    -- All supported files: https://github.com/SonarSource/sonar-iac
    enabled = false,
  },
  java = {
    enabled = true,
    await_jdtls = true,
  },
  javascript = {
    enabled = false, -- Requires node >= 18.17.0
    clientNodePath = vim.fn.exepath "node",
  },
  php = {
    enabled = false,
  },
  python = {
    enabled = false,
  },
  text = {
    enabled = false,
  },
  xml = {
    enabled = false,
  },
}
