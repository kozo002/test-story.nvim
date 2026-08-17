local M = {}

---Load a fixture file into a buffer with an explicit filetype.
---@param name string file name under `tests/fixtures`
---@param filetype string
---@return integer bufnr
function M.fixture(name, filetype)
  local path = vim.fn.fnamemodify("tests/fixtures/" .. name, ":p")
  local bufnr = vim.fn.bufadd(path)
  vim.fn.bufload(bufnr)
  vim.bo[bufnr].filetype = filetype
  return bufnr
end

---Flatten a story tree into `{ depth, kind, title, pending }` rows, which is
---far easier to assert on than the nested structure.
---@param root TestStory.Node
---@return table[]
function M.flatten(root)
  local rows = {}
  local function walk(node, depth)
    for _, child in ipairs(node.children) do
      table.insert(rows, {
        depth = depth,
        kind = child.kind,
        keyword = child.keyword,
        title = child.title,
        pending = child.pending,
      })
      walk(child, depth + 1)
    end
  end
  walk(root, 0)
  return rows
end

---@param root TestStory.Node
---@return string[] `"<indent><kind>: <title>"` per node
function M.outline(root)
  local out = {}
  for _, row in ipairs(M.flatten(root)) do
    table.insert(out, string.rep("  ", row.depth) .. row.kind .. ": " .. row.title)
  end
  return out
end

return M
