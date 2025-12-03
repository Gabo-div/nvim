local map = vim.keymap.set

vim.api.nvim_create_user_command("FormatDisable", function(args)
  if args.bang then
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, {
  desc = "Disable autoformat-on-save",
  bang = true,
})

vim.api.nvim_create_user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, {
  desc = "Re-enable autoformat-on-save",
})

-- general
map("n", "<C-s>", "<cmd>w<cr><esc>", { desc = "[S]ave" })
map("n", "<C-h>", "<C-w>h", { noremap = true, silent = true })
map("n", "<C-j>", "<C-w>j", { noremap = true, silent = true })
map("n", "<C-k>", "<C-w>k", { noremap = true, silent = true })
map("n", "<C-l>", "<C-w>l", { noremap = true, silent = true })

-- oil
local oil = require "oil"
map("n", "<leader>e", function()
  oil.open()
end, { desc = "[E]xplore Files" })
map("n", "<leader>E", function()
  oil.open "."
end, { desc = "[E]xplore Files Root" })

-- telescope
local builtin = require "telescope.builtin"
map("n", "<leader>ff", builtin.find_files, { desc = "[F]ind [F]iles" })
map("n", "<leader>fg", builtin.live_grep, { desc = "[F]ind [G]rep" })
map("n", "<leader>fb", builtin.buffers, { desc = "[F]ind [B]uffers" })
map("n", "<leader>ft", "<CMD>Telescope themes<CR>", { desc = "[F]ind [T]hemes" })

-- lsp
map("n", "gd", vim.lsp.buf.definition, { desc = "[G]o [D]efinition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "[G]o [D]eclaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "[G]o [I]mplementation" })
map("n", "gi", vim.lsp.buf.hover, { desc = "[G]o [I]nformation" })

-- trouble
local trouble = require "trouble"
map("n", "<leader>dS", function()
  trouble.toggle {
    mode = "diagnostics",
  }
end, { desc = "Diagnostics" })

map("n", "<leader>ds", function()
  trouble.toggle {
    mode = "diagnostics",
    filter = { buf = 0 },
  }
end, { desc = "Buffer Diagnostics" })

-- harpoon
local harpoon = require "harpoon"

-- vim.keymap.set("n", "<C-h>", function() harpoon:list():select(1) end)
-- vim.keymap.set("n", "<C-t>", function() harpoon:list():select(2) end)
-- vim.keymap.set("n", "<C-n>", function() harpoon:list():select(3) end)
-- vim.keymap.set("n", "<C-s>", function() harpoon:list():select(4) end)

-- Toggle previous & next buffers stored within Harpoon list
-- vim.keymap.set("n", "<C-S-P>", function() harpoon:list():prev() end)
-- vim.keymap.set("n", "<C-S-N>", function() harpoon:list():next() end)

harpoon:setup {}

local conf = require("telescope.config").values
local entry_display = require "telescope.pickers.entry_display"
local has_devicons, devicons = pcall(require, "nvim-web-devicons")

local function toggle_telescope(harpoon_files)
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

vim.keymap.set("n", "<C-e>", function()
  toggle_telescope(harpoon:list())
end, { desc = "Open harpoon window" })

vim.keymap.set("n", "<leader>a", function()
  local list = harpoon:list()
  local current_file = vim.fn.expand "%:."
  local index_to_remove = nil

  for i, item in ipairs(list.items) do
    if item.value == current_file then
      index_to_remove = i
      break
    end
  end

  if index_to_remove then
    table.remove(list.items, index_to_remove)
  else
    list:add()
  end
end, { desc = "Toggle harpoon file" })
