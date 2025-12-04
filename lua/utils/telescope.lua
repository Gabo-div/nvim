local M = {}

local conf = require("telescope.config").values
local entry_display = require "telescope.pickers.entry_display"
local has_devicons, devicons = pcall(require, "nvim-web-devicons")

M.harpoon_files = function(harpoon_files)
  local file_paths = {}

  for _, item in ipairs(harpoon_files.items) do
    if item.value and item.value ~= "" then
      table.insert(file_paths, item.value)
    end
  end

  local displayer = entry_display.create {
    separator = " ",
    items = {
      { width = 2 },
      { remaining = true },
    },
  }

  local make_display = function(entry)
    local filename = vim.fn.fnamemodify(entry.value, ":t")

    local icon, icon_highlight = "📄", "TelescopeResultsIdentifier"
    if has_devicons then
      local extension = vim.fn.fnamemodify(entry.value, ":e")
      icon, icon_highlight = devicons.get_icon(filename, extension, { default = true })
    end

    return displayer {
      { icon, icon_highlight },
      filename,
    }
  end

  require("telescope.pickers")
    .new({}, {
      prompt_title = "Harpoon",
      initial_mode = "normal",
      finder = require("telescope.finders").new_table {
        results = file_paths,
        entry_maker = function(entry)
          return {
            value = entry,
            display = make_display,
            ordinal = entry,
          }
        end,
      },
      previewer = conf.file_previewer {},
      sorter = conf.generic_sorter {},
    })
    :find()
end

return M
