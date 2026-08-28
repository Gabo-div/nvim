-- Syncs sqls (SQL language server) connections with dbee's own connections,
-- so completion is schema-aware without keeping a separate sqls config.
local M = {}

-- dbee "type" -> sqls "driver"
local driver_map = {
  postgres = "postgresql",
  postgresql = "postgresql",
  redshift = "postgresql",
  mysql = "mysql",
  sqlite = "sqlite3",
  sqlite3 = "sqlite3",
  mssql = "mssql",
  sqlserver = "mssql",
}

-- Reads the same default sources dbee itself loads connections from
-- (see dbee/lua/dbee/config.lua), independent of dbee's own setup/load
-- order so this can run before dbee has initialized.
local function dbee_connections()
  local ok, sources = pcall(require, "dbee.sources")
  if not ok then
    return {}
  end

  local specs = {}
  vim.list_extend(specs, sources.EnvSource:new("DBEE_CONNECTIONS"):load())
  vim.list_extend(specs, sources.FileSource:new(vim.fn.stdpath "state" .. "/dbee/persistence.json"):load())

  local conns = {}
  for _, spec in ipairs(specs) do
    local driver = driver_map[spec.type]
    if driver and spec.url then
      table.insert(conns, {
        alias = spec.id,
        driver = driver,
        dataSourceName = spec.url,
      })
    end
  end
  return conns
end

---@return table sqls `settings` table for `vim.lsp.config`
function M.settings()
  return {
    sqls = {
      connections = dbee_connections(),
    },
  }
end

---Keeps sqls' active connection following dbee's active connection.
---Safe to call multiple times (e.g. once per LspAttach); registers the
---dbee listener only once per client.
---@param client vim.lsp.Client
function M.sync_active_connection(client)
  if client._dbee_sync_registered then
    return
  end
  client._dbee_sync_registered = true

  local ok, dbee = pcall(require, "dbee")
  if not ok then
    return
  end

  dbee.api.core.register_event_listener("current_connection_changed", function(data)
    if client:is_stopped() then
      return
    end
    if not data or not data.conn_id then
      return
    end
    -- sqls doesn't advertise `executeCommandProvider`, so `client:exec_cmd`
    -- refuses it client-side; send the raw request instead.
    client:request("workspace/executeCommand", {
      command = "switchConnections",
      arguments = { data.conn_id },
    }, nil, 0)
  end)
end

return M
