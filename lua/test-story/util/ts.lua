---Thin tree-sitter helpers shared by the parsers.
local M = {}

---@param bufnr integer
---@param lang string
---@return TSNode|nil root
---@return string|nil err
function M.root(bufnr, lang)
  local ok, parser = pcall(vim.treesitter.get_parser, bufnr, lang)
  if not ok or not parser then
    return nil, string.format("tree-sitter parser for '%s' is not available", lang)
  end
  local tree = parser:parse()[1]
  if not tree then
    return nil, string.format("failed to parse buffer as '%s'", lang)
  end
  return tree:root()
end

---@param node TSNode|nil
---@param bufnr integer
---@return string|nil
function M.text(node, bufnr)
  if not node then
    return nil
  end
  return vim.treesitter.get_node_text(node, bufnr)
end

---@param node TSNode
---@param name string
---@return TSNode|nil
function M.field(node, name)
  return node:field(name)[1]
end

---First named child of `node`, ignoring comments.
---@param node TSNode|nil
---@return TSNode|nil
function M.first_named_child(node)
  if not node then
    return nil
  end
  for child in node:iter_children() do
    if child:named() and child:type() ~= "comment" then
      return child
    end
  end
  return nil
end

---Run a query and return one table of `capture name -> TSNode` per match.
---@param bufnr integer
---@param lang string
---@param query_src string
---@return table<string, TSNode>[]|nil matches
---@return string|nil err
function M.matches(bufnr, lang, query_src)
  local root, err = M.root(bufnr, lang)
  if not root then
    return nil, err
  end

  local ok, query = pcall(vim.treesitter.query.parse, lang, query_src)
  if not ok then
    return nil, tostring(query)
  end

  local results = {}
  for _, match in query:iter_matches(root, bufnr, 0, -1) do
    local captures = {}
    for id, nodes in pairs(match) do
      -- Neovim >= 0.10 hands back a list of nodes per capture; older
      -- versions hand back a bare node.
      captures[query.captures[id]] = type(nodes) == "table" and nodes[1] or nodes
    end
    table.insert(results, captures)
  end
  return results
end

---Collapse a source snippet into a single readable line.
---@param text string|nil
---@param max_len integer|nil
---@return string
function M.oneline(text, max_len)
  if not text or text == "" then
    return ""
  end
  local collapsed = vim.trim((text:gsub("%s+", " ")))
  max_len = max_len or 60
  if #collapsed > max_len then
    collapsed = collapsed:sub(1, max_len - 1) .. "…"
  end
  return collapsed
end

return M
