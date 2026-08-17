# test-story.nvim

Read a test file as a story, not as code.

`test-story.nvim` statically analyses your spec files with tree-sitter and shows
the `describe` / `context` / `it` hierarchy as a compact outline in a floating
window — so you can answer "what does this thing actually promise to do?"
without scrolling through setup, mocks and assertions.

> 日本語の README は [README.ja.md](README.ja.md) にあります。

```
       ╭────────────── Test Story ──────────────╮
       │ spec/services/user_service_spec.rb     │
       │                                        │
       │ ▾ UserService  (5)                     │
       │   ▾ #create  (4)                       │
       │     ▾ with valid attributes  (2)       │
       │       • creates a user                 │
       │       • sends a confirmation email     │
       │     ▾ with invalid attributes  (2)     │
       │       • is_expected.not_to be_valid    │
       │       ○ is not implemented yet         │
       │   ▾ #destroy  (1)                      │
       │     • removes the user                 │
       ╰────────────────────────────────────────╯
```

## Features

- **Static analysis, no test run.** Nothing is executed, so it works on any
  branch, any machine, with no test environment set up.
- **RSpec and Vitest/Jest out of the box.** Ruby (`describe`, `context`,
  `feature`, `it`, `specify`, `scenario`, …) and JavaScript/TypeScript
  (`describe`, `it`, `test`, `bench`, …, including `.skip` / `.todo` / `.only`).
- **Skipped cases are called out.** `xit`, `it.skip` and `test.todo` render with
  a distinct icon and highlight so pending promises stay visible.
- **Jump to source.** Press `<CR>` on any line to land on the exact
  `describe`/`it` it came from.
- **Pluggable parsers.** Any table with `filetypes` and `parse(bufnr)` can be
  registered, so a new framework is roughly 100 lines of Lua.

## Requirements

- Neovim >= 0.10
- tree-sitter parsers for the languages you want to analyse
  (`:TSInstall ruby typescript javascript tsx`)

## Installation

[lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "kozo002/test-story.nvim",
  cmd = { "TestStory", "TestStoryToggle" },
  keys = {
    { "<leader>ts", "<cmd>TestStoryToggle<cr>", desc = "Test story" },
  },
  opts = {},
}
```

[packer.nvim](https://github.com/wbthomason/packer.nvim):

```lua
use({
  "kozo002/test-story.nvim",
  config = function()
    require("test-story").setup()
  end,
})
```

`setup()` is optional — the plugin works with its defaults as soon as it is on
your `runtimepath`.

## Usage

| Command            | Description                                        |
| ------------------ | -------------------------------------------------- |
| `:TestStory`       | Open the story for the current buffer               |
| `:TestStoryToggle` | Open it, or close it if it is already open          |
| `:TestStoryClose`  | Close the story window                              |

Inside the story window:

| Key            | Action                                    |
| -------------- | ----------------------------------------- |
| `<CR>`, `o`    | Jump to the source of the line under the cursor |
| `R`            | Re-parse the source buffer and redraw      |
| `q`, `<Esc>`   | Close                                      |

## Configuration

Defaults:

```lua
require("test-story").setup({
  window = {
    width = 0.6,          -- ratio of `columns`, or an absolute count if > 1
    height = 0.7,         -- ratio of `lines`, or an absolute count if > 1
    min_width = 40,
    max_width = 120,
    border = "rounded",
    title = " Test Story ",
    title_pos = "center",
    winblend = 0,
  },
  icons = {
    group = "▾",
    example = "•",
    pending = "○",
  },
  indent = "  ",
  show_source_path = true,
  auto_close_on_jump = true,
  keymaps = {
    close = { "q", "<Esc>" },
    jump = { "<CR>", "o" },
    refresh = { "R" },
  },
})
```

### Highlight groups

All groups are defined with `default = true`, so your colorscheme wins if it
defines them.

| Group                    | Links to        |
| ------------------------ | --------------- |
| `TestStoryPath`          | `Comment`       |
| `TestStoryGroup`         | `Title`         |
| `TestStoryGroupIcon`     | `Delimiter`     |
| `TestStoryExample`       | `Normal`        |
| `TestStoryExampleIcon`   | `DiagnosticOk`  |
| `TestStoryPending`       | `Comment`       |
| `TestStoryPendingIcon`   | `DiagnosticWarn`|
| `TestStoryCount`         | `Comment`       |

## Adding a parser

```lua
require("test-story.parsers").register({
  name = "gotest",
  filetypes = { "go" },
  ---@return TestStory.Node|nil root, string|nil err
  parse = function(bufnr)
    local node = require("test-story.core.node")
    -- Collect a flat list of nodes with their source ranges...
    local nodes = { --[[ node.new({ kind = "example", title = ..., range = { srow, scol, erow, ecol } }) ]] }
    -- ...and let the core nest them by containment.
    return node.build_tree(nodes)
  end,
})
```

Registered parsers take priority over the built-ins, so you can also override
`rspec` or `jest` this way.

## Known limitations

- Dynamically generated cases (`describe.each([...])(...)`, `it "#{name}"`,
  loops that call `it` in a block) are shown as written in the source, not
  expanded per case.
- Titles built from interpolation are rendered with the interpolation syntax
  intact (`"returns #{expected}"`).
- Only the current buffer is analysed; there is no project-wide index yet.

## Development

```sh
make test          # clone plenary + nvim-treesitter into .tests/ and run the suite
make lint          # luacheck
make format        # stylua
```

## License

[MIT](LICENSE)
