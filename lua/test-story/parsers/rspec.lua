---RSpec / minitest-spec parser.
---
---Matches any Ruby method call that takes a block and whose name is a known
---RSpec DSL keyword, e.g. `RSpec.describe User do`, `context "when ..." do`,
---`it { is_expected.to be_valid }`.
local node = require("test-story.core.node")
local ts = require("test-story.util.ts")

local M = {}

M.name = "rspec"
M.lang = "ruby"
M.filetypes = { "ruby" }

local GROUP_KEYWORDS = {
  describe = true,
  context = true,
  feature = true,
  xdescribe = true,
  xcontext = true,
  fdescribe = true,
  fcontext = true,
  shared_examples = true,
  shared_examples_for = true,
  shared_context = true,
}

local EXAMPLE_KEYWORDS = {
  it = true,
  its = true,
  specify = true,
  example = true,
  scenario = true,
  xit = true,
  xspecify = true,
  xexample = true,
  xscenario = true,
  fit = true,
  fspecify = true,
  fexample = true,
  fscenario = true,
  pending = true,
}

local QUERY = [[
  (call
    method: (identifier) @keyword
    block: [(do_block) (block)] @body) @call
]]

---@param str_node TSNode
---@param bufnr integer
---@return string
local function string_text(str_node, bufnr)
  local parts = {}
  for child in str_node:iter_children() do
    local kind = child:type()
    if kind == "string_content" or kind == "escape_sequence" or kind == "interpolation" then
      table.insert(parts, ts.text(child, bufnr) or "")
    end
  end
  if #parts > 0 then
    return table.concat(parts)
  end
  -- Empty string literal, or a literal shape the grammar spells differently.
  local raw = ts.text(str_node, bufnr) or ""
  return (raw:gsub("^%%?[qQ]?[%('\"|{%[]", ""):gsub("['\"|%)}%]]$", ""))
end

---@param call TSNode
---@param bufnr integer
---@return string|nil
local function title_of(call, bufnr)
  local arg = ts.first_named_child(ts.field(call, "arguments"))
  if not arg then
    return nil
  end

  local kind = arg:type()
  if kind == "string" or kind == "bare_string" then
    return string_text(arg, bufnr)
  elseif kind == "simple_symbol" or kind == "symbol" or kind == "hash_key_symbol" then
    return ((ts.text(arg, bufnr) or ""):gsub("^:", ""))
  end
  -- `describe User do`, `describe described_class do`, ...
  return ts.oneline(ts.text(arg, bufnr))
end

---@param bufnr integer
---@return TestStory.Node|nil root
---@return string|nil err
function M.parse(bufnr)
  local matches, err = ts.matches(bufnr, M.lang, QUERY)
  if not matches then
    return nil, err
  end

  local nodes = {}
  for _, captures in ipairs(matches) do
    local keyword = ts.text(captures.keyword, bufnr)
    local kind = GROUP_KEYWORDS[keyword] and "group" or (EXAMPLE_KEYWORDS[keyword] and "example" or nil)
    if kind then
      local title = title_of(captures.call, bufnr)
      if not title or title == "" then
        -- One liner such as `it { is_expected.to be_valid }`: describe it by
        -- the body itself, which is the only intent the author wrote down.
        local body = ((ts.text(captures.body, bufnr) or ""):gsub("^{", ""):gsub("}$", ""))
        title = ts.oneline(body)
      end
      local srow, scol, erow, ecol = captures.call:range()
      table.insert(
        nodes,
        node.new({
          kind = kind,
          keyword = keyword,
          title = title,
          pending = keyword:sub(1, 1) == "x" or keyword == "pending",
          range = { srow, scol, erow, ecol },
        })
      )
    end
  end

  return node.build_tree(nodes)
end

return M
