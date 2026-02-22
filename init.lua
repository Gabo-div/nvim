vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"

for _, v in ipairs(vim.fn.readdir(vim.g.base46_cache)) do
  dofile(vim.g.base46_cache .. v)
end

require "options"
require "configs.lazy"
require "configs.signs"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
