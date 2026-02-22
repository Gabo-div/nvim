-- DAP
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
