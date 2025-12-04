vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"

dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")
dofile(vim.g.base46_cache .. "treesitter")

require "options"
require "configs.lazy"
require "mappings"
require "autocmds"
