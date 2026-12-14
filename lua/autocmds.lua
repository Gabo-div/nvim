vim.api.nvim_create_autocmd("FileType", {
  pattern = "python",
  callback = function()
    vim.treesitter.start()
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    vim.bo.tabstop = 4
    vim.bo.shiftwidth = 4
  end,
})
