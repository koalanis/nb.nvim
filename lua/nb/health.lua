local config = require("nb.config")

local M = {}

function M.check()
  vim.health.start("nb.nvim")

  if vim.fn.executable(config.options.bin) == 1 then
    local version = vim.fn.system({ config.options.bin, "version" }):gsub("\n.*", "")
    vim.health.ok("`" .. config.options.bin .. "` found: " .. version)
  else
    vim.health.error("`" .. config.options.bin .. "` not found on PATH", {
      "Install nb: https://github.com/xwmx/nb",
    })
  end

  if pcall(require, "telescope") then
    vim.health.ok("telescope.nvim installed")
    if config.options.telescope then
      local ok = pcall(function()
        return require("telescope").extensions.nb
      end)
      if ok then
        vim.health.ok("telescope extension loaded")
      else
        vim.health.warn("telescope extension not loaded (call require('nb').setup() first)")
      end
    end
  else
    vim.health.warn("telescope.nvim not found", {
      "Notes/grep/tags/notebooks pickers require telescope.nvim",
    })
  end

  if vim.fn.executable("rg") == 1 then
    vim.health.ok("ripgrep found (used for grep and backlinks)")
  else
    vim.health.warn("ripgrep not found", {
      ":NbGrep and :NbBacklinks rely on telescope's ripgrep-backed pickers",
    })
  end
end

return M
