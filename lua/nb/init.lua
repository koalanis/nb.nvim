local config = require("nb.config")

local M = {}

--- Apply buffer-local mappings inside a note buffer that belongs to one of
--- `nb`'s notebooks.
--- @param buf integer
local function attach(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  if path == "" then
    return
  end

  local links = require("nb.links")
  local nb_name = links.notebook_for(path)
  if not nb_name then
    return
  end

  local maps = config.options.mappings
  local function map(lhs, rhs, desc)
    if lhs then
      vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = "nb: " .. desc })
    end
  end

  map(maps.follow_link, function()
    if not links.follow() then
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<CR>", true, false, true), "n", false)
    end
  end, "follow link")

  map(maps.backlinks, "<Cmd>NbBacklinks<CR>", "backlinks")
  map(maps.new_note, "<Cmd>NbNew<CR>", "new note")
  map(maps.today, "<Cmd>NbToday<CR>", "today's note")
  map(maps.notes, "<Cmd>NbNotes<CR>", "find notes")
  map(maps.grep, "<Cmd>NbGrep<CR>", "grep notes")
  map(maps.tags, "<Cmd>NbTags<CR>", "tags")
  map(maps.notebooks, "<Cmd>NbNotebooks<CR>", "switch notebook")
  map(maps.explore, "<Cmd>NbExplore<CR>", "explore notebook")
  map(maps.delete, "<Cmd>NbDelete<CR>", "delete note")
end

--- @param opts NbConfig|nil
function M.setup(opts)
  config.setup(opts)

  require("nb.commands").setup()

  if config.options.telescope then
    local ok, telescope = pcall(require, "telescope")
    if ok then
      telescope.load_extension("nb")
    end
  end

  vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = vim.api.nvim_create_augroup("nb_nvim_attach", { clear = true }),
    pattern = "*.md",
    callback = function(args)
      attach(args.buf)
    end,
  })
end

return M
