---Parser registry.
---
---A parser is any table with `name`, `filetypes` and `parse(bufnr)`, where
---`parse` returns a root `TestStory.Node` or `nil, err`.
local M = {}

---@class TestStory.Parser
---@field name string
---@field filetypes string[]
---@field parse fun(bufnr: integer): TestStory.Node|nil, string|nil

---@type TestStory.Parser[]
M.registry = {
  require("test-story.parsers.rspec"),
  require("test-story.parsers.jest"),
}

---Register a custom parser. Later registrations win over the built-ins.
---@param parser TestStory.Parser
function M.register(parser)
  table.insert(M.registry, 1, parser)
end

---@param bufnr integer
---@return TestStory.Parser|nil
function M.for_buf(bufnr)
  local ft = vim.bo[bufnr].filetype
  for _, parser in ipairs(M.registry) do
    if vim.tbl_contains(parser.filetypes, ft) then
      return parser
    end
  end
  return nil
end

return M
