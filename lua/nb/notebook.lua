local cli = require("nb.cli")

local M = {}

--- List the names of all (unarchived) notebooks.
--- @return string[]
function M.list()
  return cli.run_or_notify({ "notebooks", "--names" }) or {}
end

--- The name of the currently selected notebook.
--- @return string|nil
function M.current()
  local lines = cli.run_or_notify({ "notebooks", "current" })
  return lines and lines[1]
end

--- Switch the current notebook.
--- @param name string
function M.use(name)
  cli.run_or_notify({ "notebooks", "use", name })
end

--- Absolute path to a notebook's root directory.
--- @param name string|nil notebook name, or nil for the current notebook
--- @return string|nil
function M.path(name)
  local lines
  if name then
    lines = cli.run_or_notify({ "notebooks", "show", name, "--path" })
  else
    lines = cli.run_or_notify({ "notebooks", "current", "--path" })
  end
  return lines and lines[1]
end

local roots_cache = nil

--- Map of notebook name -> absolute root path, cached for the session.
--- @return table<string, string>
function M.roots()
  if not roots_cache then
    roots_cache = {}
    for _, name in ipairs(M.list()) do
      roots_cache[name] = M.path(name)
    end
  end
  return roots_cache
end

--- Drop the cached notebook root paths (e.g. after adding/removing one).
function M.clear_cache()
  roots_cache = nil
end

return M
