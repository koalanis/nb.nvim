local cli = require("nb.cli")
local config = require("nb.config")
local notebook = require("nb.notebook")

local M = {}

--- @class NbNote
--- @field id string the `notebook:id` (or bare `id`) used by `nb` to address this item
--- @field path string absolute path to the note file
--- @field notebook string|nil notebook name, if known
--- @field title string display title (first heading, or filename)

--- Derive a display title for a note from its first line.
--- @param path string
--- @return string
function M.title_for(path)
  local ok, lines = pcall(vim.fn.readfile, path, "", 1)
  if ok and lines[1] and lines[1]:match("%S") then
    local heading = lines[1]:match("^#+%s*(.+)$")
    return heading or lines[1]
  end
  return vim.fn.fnamemodify(path, ":t:r")
end

--- List notes.
--- @param opts table|nil
---   - notebook: string|nil scope to a single notebook (defaults to current)
---   - all_notebooks: boolean scope across every notebook
---   - tag: string|nil filter by tag
--- @return NbNote[]
function M.list(opts)
  opts = opts or {}
  -- `false` is a sentinel for "current notebook, no explicit prefix" -- a
  -- bare `{ nil }` would have length 0 under `ipairs` and iterate zero times.
  local notebooks
  if opts.all_notebooks then
    notebooks = notebook.list()
  elseif opts.notebook then
    notebooks = { opts.notebook }
  else
    notebooks = { false }
  end

  local entries = {}
  for _, name in ipairs(notebooks) do
    local args = { "ls", "-a", "--no-header", "--no-footer", "--paths" }
    if opts.tag then
      vim.list_extend(args, { "--tag", opts.tag })
    end
    if name then
      args[#args + 1] = name .. ":"
    end

    local lines = cli.run_or_notify(args) or {}
    local nb_name = name or notebook.current()
    for _, line in ipairs(lines) do
      local id, path = line:match("^%[([^%]]+)%]%s+(.+)$")
      if id and path then
        entries[#entries + 1] = {
          id = id,
          path = path,
          notebook = nb_name,
          title = M.title_for(path),
        }
      end
    end
  end
  return entries
end

--- Find the first note whose title matches exactly (case-insensitive).
--- @param title string
--- @param opts table|nil same as `list`
--- @return NbNote|nil
function M.find_by_title(title, opts)
  for _, entry in ipairs(M.list(opts)) do
    if entry.title:lower() == title:lower() then
      return entry
    end
  end
  return nil
end

--- Find the note entry for an absolute file path.
--- @param path string
--- @param opts table|nil same as `list`
--- @return NbNote|nil
function M.find_by_path(path, opts)
  for _, entry in ipairs(M.list(opts)) do
    if entry.path == path then
      return entry
    end
  end
  return nil
end

--- Open a note in the current window.
--- @param entry NbNote|string note table or path
function M.open(entry)
  local path = type(entry) == "table" and entry.path or entry
  vim.cmd.edit(vim.fn.fnameescape(path))
end

--- Create a new note via `nb add` and open it.
---
--- Runs with EDITOR=true so `nb` writes the templated `# Title` file
--- without spawning a nested editor process.
--- @param opts table
---   - title: string (required)
---   - tags: string|nil comma-separated tags
---   - folder: string|nil
---   - notebook: string|nil
--- @return NbNote|nil
function M.create(opts)
  opts = opts or {}
  if not opts.title or opts.title == "" then
    vim.notify("nb: a title is required to create a note", vim.log.levels.ERROR)
    return nil
  end

  -- Always pass an explicit notebook prefix: `nb add` only includes the
  -- `notebook:` prefix in its "Added: ..." output when one was given on
  -- the command line, and we need it to reliably parse the result.
  local target_notebook = opts.notebook or notebook.current()

  local args = { "add", "--title", opts.title }
  if opts.tags then
    vim.list_extend(args, { "--tags", opts.tags })
  end
  if opts.folder then
    vim.list_extend(args, { "--folder", opts.folder })
  end
  if target_notebook then
    args[#args + 1] = target_notebook .. ":"
  end

  local prev_editor = vim.env.EDITOR
  vim.env.EDITOR = "true"
  local ok, lines, err = cli.run(args)
  vim.env.EDITOR = prev_editor

  if not ok then
    vim.notify("nb: " .. table.concat(lines, "\n") .. "\n" .. err, vim.log.levels.ERROR)
    return nil
  end

  -- `nb add` only includes the `notebook:` prefix in its output when the
  -- target notebook differs from the globally "current" one; otherwise it
  -- prints bare `[id] filename "Title"`.
  local added = table.concat(lines, "\n")
  local id, nb_name, filename = added:match("Added:%s*%[(.-)%]%s+(.-):(.-)%s")
  if not nb_name then
    id, filename = added:match("Added:%s*%[(.-)%]%s+(%S+)%s")
    nb_name = target_notebook
  end
  if not (nb_name and filename) then
    vim.notify("nb: created note but could not parse output:\n" .. added, vim.log.levels.WARN)
    return nil
  end

  local root = notebook.path(nb_name)
  if not root then
    return nil
  end

  local entry = {
    id = id,
    path = root .. "/" .. filename,
    notebook = nb_name,
    title = opts.title,
  }
  M.open(entry)
  return entry
end

--- Open (or create) today's daily note.
function M.today()
  local title = os.date("%Y-%m-%d")
  local entry = M.find_by_title(title)
  if entry then
    M.open(entry)
  else
    M.create({ title = title, tags = config.options.daily_tag })
  end
end

--- Delete a note (with confirmation).
--- @param entry NbNote
function M.delete(entry)
  local choice = vim.fn.confirm(("Delete %q?"):format(entry.title), "&Yes\n&No", 2)
  if choice ~= 1 then
    return
  end
  cli.run_or_notify({ "delete", entry.id, "--force" })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_get_name(buf) == entry.path then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end
end

return M
