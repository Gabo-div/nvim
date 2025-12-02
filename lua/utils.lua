--[[
Implements 4 methods:
  get_current_method_name() - return a method name.
  get_current_class_name() - return a class name where the cursor is
  get_current_package_name() - return a package name of the current file
  get_current_full_class_name() - return a full class name (package + class name)
  get_current_full_method_name(delimiter) - return a full method name (package + class + [delimiter] + method name)
--]]
local ts_utils = require "nvim-treesitter.ts_utils"

local M = {}

-- Find nodes by type
function find_node_by_type(expr, type_name)
  while expr do
    if expr:type() == type_name then
      break
    end
    expr = expr:parent()
  end
  return expr
end

-- Find child nodes by type
function find_child_by_type(expr, type_name)
  local id = 0
  local expr_child = expr:child(id)
  while expr_child do
    if expr_child:type() == type_name then
      break
    end
    id = id + 1
    expr_child = expr:child(id)
  end

  return expr_child
end

-- Get Current Method Name
function M.get_current_method_name()
  local current_node = ts_utils.get_node_at_cursor()
  if not current_node then
    return nil
  end

  local expr = find_node_by_type(current_node, "method_declaration")
  if not expr then
    return nil
  end

  local child = find_child_by_type(expr, "identifier")
  if not child then
    return nil
  end
  return vim.treesitter.get_node_text(child, 0)
end

-- Get Current Class Name
function M.get_current_class_name()
  local current_node = ts_utils.get_node_at_cursor()
  if not current_node then
    return nil
  end

  local class_declaration = find_node_by_type(current_node, "class_declaration")
  if not class_declaration then
    return nil
  end

  local child = find_child_by_type(class_declaration, "identifier")
  if not child then
    return nil
  end
  return vim.treesitter.get_node_text(child, 0)
end

-- Get Current Package Name
function M.get_current_package_name()
  local current_node = ts_utils.get_node_at_cursor()
  if not current_node then
    return nil
  end

  local program_expr = find_node_by_type(current_node, "program")
  if not program_expr then
    return nil
  end
  local package_expr = find_child_by_type(program_expr, "package_declaration")
  if not package_expr then
    return nil
  end

  local child = find_child_by_type(package_expr, "scoped_identifier")
  if not child then
    return nil
  end
  return vim.treesitter.get_node_text(child, 0)
end

-- Get Current Full Class Name
function M.get_current_full_class_name()
  local package = M.get_current_package_name()
  local class = M.get_current_class_name()
  return package .. "." .. class
end

-- Get Current Full Method Name with delimiter or default '.'
function M.get_current_full_method_name(delimiter)
  delimiter = delimiter or "."
  local full_class_name = M.get_current_full_class_name()
  local method_name = M.get_current_method_name()
  return full_class_name .. delimiter .. method_name
end

local function get_parent_dir(path)
  -- Usa un patrón para eliminar el último segmento de la ruta.
  -- Esto reemplaza el comportamiento de 'fnamemodify(path, ":h")'.
  local parent_dir = path:gsub("/[^/]*$", "")
  return parent_dir == "" and "/" or parent_dir
end

M.get_current_module_artifact_id = function()
  -- 🔑 CORRECCIÓN 1: Usar vim.fn.getcwd() o expand('%:p:h') directamente
  -- Usamos 'vim.fn.expand("%:p:h")' para obtener el directorio del buffer actual.
  local current_dir = vim.fn.expand "%:p:h"
  -- Esta es la ruta base del proyecto (donde está el pom.xml raíz o el mvnw)
  local root_dir = require("jdtls.setup").find_root { "gradlew", "mvnw", ".git" }

  -- Para evitar problemas de rutas relativas o terminaciones
  root_dir = root_dir:gsub("/$", "") -- Eliminar barra final

  while true do
    local pom_path = current_dir .. "/pom.xml"

    if vim.fn.filereadable(pom_path) == 1 then
      local content = vim.fn.readfile(pom_path)
      local pom_content = table.concat(content, "\n")

      -- 🔑 Lógica Clave: Si el packaging NO es 'pom', es un módulo con código testeable (jar, war, etc.)
      local is_pom_packaging = pom_content:match "<packaging>%s*pom%s*</packaging>"

      if not is_pom_packaging then
        -- Si no es POM packaging, este es nuestro submódulo. Buscamos el artifactId.

        local artifact_id = nil
        -- Buscamos el artifactId en el POM, pero ignoramos el de la etiqueta <parent>
        for _, line in ipairs(content) do
          -- Evita el artifactId del <parent> si están en la misma línea (común en POMs)
          if line:match "<artifactId>(.-)</artifactId>" and not line:match "<parent>" then
            artifact_id = line:match "<artifactId>%s*(.-)%s*</artifactId>"
            if artifact_id then
              -- Limpia y devuelve el artifactId del submódulo
              return artifact_id:gsub("^%s*(.-)%s*$", "%1")
            end
          end
        end
      end
    end

    -- 🔑 CORRECCIÓN 2: Condición de Parada
    -- Si el directorio actual es igual a la raíz del proyecto, paramos.
    if current_dir == root_dir or current_dir == "/" then
      break
    end

    -- Subir un directorio.
    local new_dir = get_parent_dir(current_dir)
    if new_dir == current_dir then
      break
    end -- Evitar bucle infinito si algo falla
    current_dir = new_dir
  end

  -- Si se llega al final y no se encontró un submódulo ejecutable, devuelve nil
  return nil
end

return M
