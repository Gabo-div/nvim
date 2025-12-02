local options = {
  view = {
    float = {
      enable = true,
      quit_on_focus_loss = true, -- Cierra el árbol si haces clic fuera
      open_win_config = {
        relative = "editor",
        border = "rounded", -- Opciones: "rounded", "single", "double", "shadow"
        width = 40,
        height = 30,
        row = 1,
        col = 1,
      },
    },
  },
}

return options
