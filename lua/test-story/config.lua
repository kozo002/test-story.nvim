local M = {}

---@class TestStory.WindowConfig
---@field width number Ratio of `columns` (<=1) or absolute column count (>1)
---@field height number Ratio of `lines` (<=1) or absolute line count (>1)
---@field min_width integer
---@field max_width integer
---@field border string|string[]
---@field title string
---@field title_pos "left"|"center"|"right"
---@field winblend integer

---@class TestStory.Config
---@field window TestStory.WindowConfig
---@field icons table<string, string>
---@field indent string
---@field show_source_path boolean
---@field auto_close_on_jump boolean
---@field keymaps table<string, string[]>
local defaults = {
  window = {
    width = 0.6,
    height = 0.7,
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
  -- Show the analysed file path as the first line of the story window.
  show_source_path = true,
  auto_close_on_jump = true,
  keymaps = {
    close = { "q", "<Esc>" },
    jump = { "<CR>", "o" },
    refresh = { "R" },
  },
}

---@type TestStory.Config
M.options = vim.deepcopy(defaults)

---@param opts TestStory.Config|nil
---@return TestStory.Config
function M.setup(opts)
  opts = opts or {}
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts)
  -- `tbl_deep_extend` merges list-like values index by index, which is never
  -- what you want for keymap lists. Replace them wholesale instead.
  for action, lhs in pairs(opts.keymaps or {}) do
    M.options.keymaps[action] = type(lhs) == "string" and { lhs } or lhs
  end
  return M.options
end

---@return TestStory.Config
function M.get()
  return M.options
end

return M
