local links = require("nb.links")
local notebook = require("nb.notebook")
local notes = require("nb.notes")

local M = {}

--- Get the `nb` telescope extension, notifying if telescope isn't available.
--- @return table|nil
local function ext()
  local ok, telescope = pcall(require, "telescope")
  if not ok then
    vim.notify("nb: telescope.nvim is required for this command", vim.log.levels.WARN)
    return nil
  end
  return telescope.extensions.nb
end

--- Create a new note, prompting for a title if one isn't provided.
--- @param title string|nil
function M.new_note(title)
  if title and title ~= "" then
    notes.create({ title = title })
    return
  end
  vim.ui.input({ prompt = "Note title: " }, function(input)
    if input and input ~= "" then
      notes.create({ title = input })
    end
  end)
end

function M.setup()
  vim.api.nvim_create_user_command("NbNew", function(cmd_opts)
    M.new_note(table.concat(cmd_opts.fargs, " "))
  end, { nargs = "*", desc = "Create a new nb note" })

  vim.api.nvim_create_user_command("NbToday", function()
    notes.today()
  end, { desc = "Open or create today's note" })

  vim.api.nvim_create_user_command("NbNotes", function()
    local e = ext()
    if e then
      e.notes()
    end
  end, { desc = "Browse notes in the current notebook" })

  vim.api.nvim_create_user_command("NbAllNotes", function()
    local e = ext()
    if e then
      e.all_notes()
    end
  end, { desc = "Browse notes across all notebooks" })

  vim.api.nvim_create_user_command("NbTags", function()
    local e = ext()
    if e then
      e.tags()
    end
  end, { desc = "Browse tags in the current notebook" })

  vim.api.nvim_create_user_command("NbNotebooks", function()
    local e = ext()
    if e then
      e.notebooks()
    end
  end, { desc = "Switch the current notebook" })

  vim.api.nvim_create_user_command("NbGrep", function()
    local e = ext()
    if e then
      e.grep()
    end
  end, { desc = "Live grep the current notebook" })

  vim.api.nvim_create_user_command("NbBacklinks", function()
    links.backlinks()
  end, { desc = "Show notes that link to the current note" })

  vim.api.nvim_create_user_command("NbExplore", function()
    local root = notebook.path()
    if not root then
      return
    end
    local ok, oil = pcall(require, "oil")
    if ok then
      oil.open(root)
    else
      vim.cmd.edit(root)
    end
  end, { desc = "Open the current notebook in a file explorer" })

  vim.api.nvim_create_user_command("NbDelete", function()
    local path = vim.api.nvim_buf_get_name(0)
    local nb_name = links.notebook_for(path)
    local entry = notes.find_by_path(path, { notebook = nb_name })
    if not entry then
      vim.notify("nb: current buffer is not a note", vim.log.levels.WARN)
      return
    end
    notes.delete(entry)
  end, { desc = "Delete the current note" })
end

return M
