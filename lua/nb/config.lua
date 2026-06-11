local M = {}

--- @class NbConfig
--- @field bin string Path to the `nb` executable
--- @field telescope boolean Whether to register the telescope extension
--- @field mappings table<string, string|false> Buffer-local mappings inside note files
local defaults = {
  bin = "nb",
  telescope = true,
  -- tag applied to notes created via `:NbToday`
  daily_tag = "journal",
  mappings = {
    follow_link = "<CR>",
    backlinks = "<leader>nb",
    new_note = "<leader>nn",
    today = "<leader>nj",
    notes = "<leader>nf",
    grep = "<leader>ng",
    tags = "<leader>nt",
    notebooks = "<leader>no",
    explore = "<leader>ne",
    delete = "<leader>nd",
  },
}

M.options = vim.deepcopy(defaults)

--- @param opts NbConfig|nil
function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
end

return M
