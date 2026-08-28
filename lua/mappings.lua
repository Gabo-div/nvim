local map = vim.keymap.set
local telescope_utils = require "utils.telescope"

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
map("n", "<C-s>", "<cmd>w<cr><esc>", { desc = "Save" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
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
map("n", "<leader>gb", builtin.git_branches, { desc = "[G]it [B]ranches" })
map("n", "<leader>fo", builtin.oldfiles, { desc = "[F]ind [O]ld Files" })
map("n", "<leader>fd", builtin.diagnostics, { desc = "[F]ind [D]iagnostics" })
map("n", "<leader>fr", builtin.lsp_references, { desc = "[F]ind [R]eferences" })

-- lsp
map("n", "gd", vim.lsp.buf.definition, { desc = "[G]o [D]efinition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "[G]o [D]eclaration" })
map("n", "gi", vim.lsp.buf.implementation, { desc = "[G]o [I]mplementation" })
map("n", "<leader>gh", vim.lsp.buf.hover, { desc = "[G]o [H]over" })

-- trouble
local trouble = require "trouble"
map("n", "<leader>dS", function()
  trouble.toggle { mode = "diagnostics" }
end, { desc = "Diagnostics" })

map("n", "<leader>ds", function()
  trouble.toggle { mode = "diagnostics", filter = { buf = 0 } }
end, { desc = "Buffer Diagnostics" })

-- harpoon
local harpoon = require "harpoon"

map("n", "<C-e>", function()
  telescope_utils.harpoon_files(harpoon:list())
end, { desc = "Harpoon Window" })

map("n", "<leader>ha", function()
  harpoon:list():add()
end, { desc = "[H]arpoon [A]dd" })

map("n", "<leader>hr", function()
  harpoon:list():remove()
end, { desc = "[H]arpoon [R]emove" })

map("n", "<leader>hc", function()
  harpoon:list():clear()
end, { desc = "[H]arpoon [C]lear" })

-- copilot
map("i", "<C-g>", function()
  require("copilot.suggestion").accept()
end, { desc = "Accept Suggestion" })

-- database
map("n", "<leader>D", function()
  require("dbee").toggle()
end, { desc = "[D]atabase" })

-- requests
-- map("n", "<leader>R", function()
--   require("responsum").toggle()
-- end, { desc = "[R]equest" })

-- git
map("n", "<leader>gb", ":Gitsigns blame_line<CR>", { desc = "[G]it [B]lame Line" })
map("n", "<leader>gB", ":Gitsigns blame<CR>", { desc = "[G]it [B]lame" })
