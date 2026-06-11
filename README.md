# nb.nvim

A thin Neovim front-end for [`nb`](https://github.com/xwmx/nb), the
plain-text notebook CLI. Notes are just markdown files that `nb` manages
(naming, tagging, git-backed sync); this plugin adds a Telescope-driven
browsing layer plus Obsidian-style `[[wiki link]]` navigation on top.

`nb` does the heavy lifting (storage, search backend, git sync). This
plugin only wires it into Neovim's UI.

## Requirements

- Neovim >= 0.10
- [`nb`](https://github.com/xwmx/nb) on your `PATH`
- [telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) (for
  the notes/grep/tags/notebooks pickers and backlinks)
- [ripgrep](https://github.com/BurntSushi/ripgrep) (used by Telescope's
  live grep)
- [oil.nvim](https://github.com/stevearc/oil.nvim) (optional, used by
  `:NbExplore` if present)

## Installation (lazy.nvim)

```lua
{
  "koalanis/nb.nvim",
  dependencies = { "nvim-telescope/telescope.nvim" },
  ft = "markdown",
  cmd = {
    "NbNew", "NbToday", "NbNotes", "NbAllNotes", "NbTags",
    "NbNotebooks", "NbGrep", "NbBacklinks", "NbExplore", "NbDelete",
  },
  opts = {},
}
```

## Commands

| Command       | Description                                          |
| ------------- | ----------------------------------------------------- |
| `:NbNew [title]`   | Create a new note (prompts for a title if omitted) |
| `:NbToday`         | Open today's daily note, creating it if needed     |
| `:NbNotes`         | Browse notes in the current notebook               |
| `:NbAllNotes`      | Browse notes across every notebook                 |
| `:NbTags`          | Browse tags, then notes tagged with the chosen tag |
| `:NbNotebooks`     | Switch the current notebook                        |
| `:NbGrep`          | Live grep the current notebook                     |
| `:NbBacklinks`     | Show notes that link to the current note           |
| `:NbExplore`       | Open the current notebook root (via oil.nvim)      |
| `:NbDelete`        | Delete the current note                            |

## Wiki links

Inside any markdown file that lives under one of your `nb` notebooks,
`[[Note Title]]` (and `[[Note Title|alias]]`) become navigable links.
Following a link to a note that doesn't exist yet offers to create it.

## Default mappings

These are buffer-local and only set inside files under an `nb` notebook.
All are configurable (or disable individual ones with `false`) via
`opts.mappings`:

| Mapping       | Action          |
| ------------- | --------------- |
| `<CR>`        | Follow `[[wiki link]]` under cursor (falls back to normal `<CR>`) |
| `<leader>nb`  | Backlinks       |
| `<leader>nn`  | New note        |
| `<leader>nj`  | Today's note    |
| `<leader>nf`  | Find notes      |
| `<leader>ng`  | Grep notes      |
| `<leader>nt`  | Tags            |
| `<leader>no`  | Switch notebook |
| `<leader>ne`  | Explore         |
| `<leader>nd`  | Delete note     |

## Configuration

```lua
require("nb").setup({
  bin = "nb",
  telescope = true,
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
})
```
