local M = {}

M.base46 = {
  theme = "kanagawa-dragon",
  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
  },
}

M.nvdash = { load_on_startup = true }

M.ui = {
  tabufline = {
    enabled = false,
  },
}

M.colorify = {
  enabled = false,
}

return M
