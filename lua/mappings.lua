local map = vim.keymap.set

-- general
map("n", "<C-s>", "<cmd>w<cr><esc>", { desc = "[S]ave" })

-- oil
local oil = require("oil")
map("n", "<leader>e", function () oil.open() end, { desc = "[E]xplore Files" })
map("n", "<leader>E", function () oil.open(".") end, { desc = "[E]xplore Files Root" })

-- telescope
local builtin = require('telescope.builtin')
map('n', '<leader>ff', builtin.find_files, { desc = '[F]ind [F]iles' })
map('n', '<leader>fg', builtin.live_grep, { desc = '[F]ind [G]rep' })
map('n', '<leader>fb', builtin.buffers, { desc = '[F]ind [B]uffers' })

-- lsp
map('n', 'gd', vim.lsp.buf.definition, { desc = '[G]o [D]efinition' })
map('n', 'gD', vim.lsp.buf.declaration, { desc = '[G]o [D]eclaration' })
map('n', 'gi', vim.lsp.buf.implementation, { desc = '[G]o [I]mplementation' })
map('n', 'gi', vim.lsp.buf.hover, { desc = '[G]o [I]nformation' })
