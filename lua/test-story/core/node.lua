---Story tree data model.
---
---Every parser produces a flat list of `TestStory.Node`s carrying their source
---range; `build_tree` turns that list into a hierarchy purely by range
---containment, so parsers never have to track nesting themselves.
local M = {}

---@class TestStory.Node
---@field kind "root"|"group"|"example"
---@field keyword string|nil The DSL function that produced the node (`describe`, `it`, ...)
---@field title string Human readable description
---@field pending boolean Whether the node is skipped/todo
---@field range integer[] `{ start_row, start_col, end_row, end_col }`, 0-indexed
---@field children TestStory.Node[]

---@param opts table
---@return TestStory.Node
function M.new(opts)
  return {
    kind = opts.kind,
    keyword = opts.keyword,
    title = opts.title or "",
    pending = opts.pending or false,
    range = opts.range or { 0, 0, 0, 0 },
    children = opts.children or {},
  }
end

---@return TestStory.Node
function M.root()
  return M.new({ kind = "root", range = { -1, 0, math.huge, 0 } })
end

---@return boolean `true` when (r1, c1) is at or before (r2, c2)
local function before_or_equal(r1, c1, r2, c2)
  if r1 ~= r2 then
    return r1 < r2
  end
  return c1 <= c2
end

---@param outer TestStory.Node
---@param inner TestStory.Node
---@return boolean
function M.contains(outer, inner)
  local o, i = outer.range, inner.range
  return before_or_equal(o[1], o[2], i[1], i[2]) and before_or_equal(i[3], i[4], o[3], o[4])
end

---Nest a flat list of nodes by source range containment.
---@param nodes TestStory.Node[]
---@return TestStory.Node root A synthetic root whose children are the top level nodes
function M.build_tree(nodes)
  table.sort(nodes, function(a, b)
    if a.range[1] ~= b.range[1] then
      return a.range[1] < b.range[1]
    end
    if a.range[2] ~= b.range[2] then
      return a.range[2] < b.range[2]
    end
    -- Same start: the node that ends last encloses the other.
    return a.range[3] > b.range[3]
  end)

  local root = M.root()
  local stack = { root }
  for _, node in ipairs(nodes) do
    while #stack > 1 and not M.contains(stack[#stack], node) do
      table.remove(stack)
    end
    table.insert(stack[#stack].children, node)
    table.insert(stack, node)
  end
  return root
end

---@param node TestStory.Node
---@return integer
function M.count_examples(node)
  local total = node.kind == "example" and 1 or 0
  for _, child in ipairs(node.children) do
    total = total + M.count_examples(child)
  end
  return total
end

return M
