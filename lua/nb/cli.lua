local config = require("nb.config")

local M = {}

--- Run an `nb` subcommand synchronously.
--- @param args string[] arguments after the `nb` binary (e.g. {"ls", "-a"})
--- @return boolean ok
--- @return string[] lines stdout split into lines (trimmed of empties)
--- @return string stderr raw stderr output
function M.run(args)
  local cmd = { config.options.bin }
  vim.list_extend(cmd, args)
  vim.list_extend(cmd, { "--no-color" })

  local result = vim.system(cmd, { text = true }):wait()
  local lines = vim.split(result.stdout or "", "\n", { trimempty = true })

  if result.code ~= 0 then
    return false, lines, result.stderr or ""
  end

  return true, lines, result.stderr or ""
end

--- Run an `nb` subcommand and notify on failure.
--- @param args string[]
--- @return string[]|nil lines
function M.run_or_notify(args)
  local ok, lines, err = M.run(args)
  if not ok then
    vim.notify("nb: " .. table.concat(lines, "\n") .. "\n" .. err, vim.log.levels.ERROR)
    return nil
  end
  return lines
end

return M
