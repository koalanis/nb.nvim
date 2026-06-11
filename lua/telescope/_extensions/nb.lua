local has_telescope, telescope = pcall(require, "telescope")
if not has_telescope then
  error("nb.nvim: telescope.nvim is required for the telescope extension")
end

local pickers = require("telescope.pickers")
local finders = require("telescope.finders")
local conf = require("telescope.config").values
local actions = require("telescope.actions")
local action_state = require("telescope.actions.state")

local cli = require("nb.cli")
local notebook = require("nb.notebook")
local notes = require("nb.notes")

--- Picker over notes (optionally scoped to a notebook/tag/all notebooks).
--- @param opts table|nil forwarded to `notes.list`, plus telescope opts
local function notes_picker(opts)
  opts = opts or {}
  local entries = notes.list(opts)

  pickers
    .new(opts, {
      prompt_title = opts.prompt_title or "Notes",
      finder = finders.new_table({
        results = entries,
        entry_maker = function(entry)
          return {
            value = entry,
            display = entry.title,
            ordinal = entry.title .. " " .. entry.path,
            path = entry.path,
            filename = entry.path,
            lnum = 1,
          }
        end,
      }),
      sorter = conf.generic_sorter(opts),
      previewer = conf.file_previewer(opts),
      attach_mappings = function(prompt_bufnr, map)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          notes.open(selection.value)
        end)
        map({ "i", "n" }, "<C-d>", function()
          local selection = action_state.get_selected_entry()
          notes.delete(selection.value)
          actions.close(prompt_bufnr)
        end)
        return true
      end,
    })
    :find()
end

--- Picker over tags in the current notebook; selecting one opens the notes
--- picker filtered to that tag.
--- @param opts table|nil
local function tags_picker(opts)
  opts = opts or {}
  local lines = cli.run_or_notify({ "ls", "--tags", "--no-header", "--no-footer" }) or {}
  local tags = {}
  for _, line in ipairs(lines) do
    local tag = line:match("^#(.+)$")
    if tag then
      tags[#tags + 1] = tag
    end
  end

  pickers
    .new(opts, {
      prompt_title = "Tags",
      finder = finders.new_table({ results = tags }),
      sorter = conf.generic_sorter(opts),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          notes_picker(vim.tbl_extend("force", opts, {
            tag = selection[1],
            prompt_title = "Notes tagged #" .. selection[1],
          }))
        end)
        return true
      end,
    })
    :find()
end

--- Picker over notebooks; selecting one switches the current notebook.
--- @param opts table|nil
local function notebooks_picker(opts)
  opts = opts or {}
  local names = notebook.list()

  pickers
    .new(opts, {
      prompt_title = "Notebooks",
      finder = finders.new_table({ results = names }),
      sorter = conf.generic_sorter(opts),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local selection = action_state.get_selected_entry()
          actions.close(prompt_bufnr)
          notebook.use(selection[1])
          vim.notify("nb: switched to notebook '" .. selection[1] .. "'")
        end)
        return true
      end,
    })
    :find()
end

--- Live grep over the contents of a notebook (defaults to the current one).
--- @param opts table|nil { notebook = string|nil, ... telescope opts }
local function grep(opts)
  opts = opts or {}
  local builtin = require("telescope.builtin")
  local root = notebook.path(opts.notebook)
  if not root then
    return
  end
  builtin.live_grep(vim.tbl_extend("force", opts, {
    cwd = root,
    prompt_title = opts.prompt_title or "Grep notes",
  }))
end

return telescope.register_extension({
  exports = {
    notes = notes_picker,
    all_notes = function(opts)
      opts = opts or {}
      opts.all_notebooks = true
      opts.prompt_title = opts.prompt_title or "All Notes"
      notes_picker(opts)
    end,
    tags = tags_picker,
    notebooks = notebooks_picker,
    grep = grep,
  },
})
