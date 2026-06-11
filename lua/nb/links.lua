local notebook = require("nb.notebook")
local notes = require("nb.notes")

local M = {}

--- Find which notebook (if any) a file belongs to.
--- @param path string absolute file path
--- @return string|nil name
--- @return string|nil root
function M.notebook_for(path)
  for name, root in pairs(notebook.roots()) do
    if root and vim.startswith(path, root .. "/") then
      return name, root
    end
  end
  return nil, nil
end

--- Find the `[[wiki link]]` under the cursor on the current line, if any.
--- @return string|nil title the link target (alias stripped)
local function link_under_cursor()
  local line = vim.api.nvim_get_current_line()
  local cursor = vim.api.nvim_win_get_cursor(0)[2] + 1 -- 1-indexed column

  for s, text, e in line:gmatch("()%[%[(.-)%]%]()") do
    if cursor >= s and cursor < e then
      return text:match("^(.-)|") or text
    end
  end
  return nil
end

--- Follow the `[[wiki link]]` under the cursor: open the matching note, or
--- offer to create it if none exists. Returns false if the cursor isn't on
--- a link, so callers can fall back to default `<CR>` behaviour.
--- @return boolean handled
function M.follow()
  local title = link_under_cursor()
  if not title then
    return false
  end

  local nb_name = M.notebook_for(vim.api.nvim_buf_get_name(0))
  local entry = notes.find_by_title(title, { notebook = nb_name })
  if entry then
    notes.open(entry)
    return true
  end

  local choice = vim.fn.confirm(("Note %q not found. Create it?"):format(title), "&Yes\n&No", 1)
  if choice == 1 then
    notes.create({ title = title, notebook = nb_name })
  end
  return true
end

--- Show all notes that link to the current note via `[[Title]]`.
function M.backlinks()
  local ok_telescope, builtin = pcall(require, "telescope.builtin")
  if not ok_telescope then
    vim.notify("nb: telescope.nvim is required for backlinks", vim.log.levels.WARN)
    return
  end

  local path = vim.api.nvim_buf_get_name(0)
  local title = notes.title_for(path)
  local _, root = M.notebook_for(path)
  root = root or notebook.path()

  builtin.grep_string({
    cwd = root,
    search = "[[" .. title .. "]]",
    use_regex = false,
    prompt_title = "Backlinks: " .. title,
  })
end

return M
