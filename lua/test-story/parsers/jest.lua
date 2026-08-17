---Vitest / Jest / Mocha parser.
---
---Matches calls whose callee resolves to a known BDD keyword, including
---modifier chains such as `it.skip(...)`, `describe.only(...)` and
---`test.todo(...)`.
local node = require("test-story.core.node")
local ts = require("test-story.util.ts")

local M = {}

M.name = "jest"
M.filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" }

local GROUP_KEYWORDS = {
  describe = true,
  suite = true,
  context = true,
  xdescribe = true,
  fdescribe = true,
}

local EXAMPLE_KEYWORDS = {
  it = true,
  test = true,
  bench = true,
  specify = true,
  xit = true,
  xtest = true,
  fit = true,
  ftest = true,
}

local PENDING_MODIFIERS = {
  skip = true,
  todo = true,
  failing = true,
  skipIf = true,
}

local FUNCTION_TYPES = {
  arrow_function = true,
  function_expression = true,
  function_declaration = true,
  generator_function = true,
  ["function"] = true,
}

local QUERY = [[
  (call_expression
    function: (_) @callee
    arguments: (arguments) @args) @call
]]

---@param bufnr integer
---@return string|nil lang
local function language_for(bufnr)
  local ft = vim.bo[bufnr].filetype
  return vim.treesitter.language.get_lang(ft) or ft
end

---Peel a `foo.bar.baz` callee down to its base identifier.
---@param callee TSNode
---@param bufnr integer
---@return string|nil name
---@return string[] modifiers
local function resolve_callee(callee, bufnr)
  local modifiers = {}
  local current = callee
  while current and current:type() == "member_expression" do
    local property = ts.field(current, "property")
    if property then
      table.insert(modifiers, 1, ts.text(property, bufnr) or "")
    end
    current = ts.field(current, "object")
  end
  if not current or current:type() ~= "identifier" then
    return nil, modifiers
  end
  return ts.text(current, bufnr), modifiers
end

---@param args TSNode
---@param bufnr integer
---@return string|nil title
---@return boolean has_body
local function inspect_arguments(args, bufnr)
  local title, has_body = nil, false
  for child in args:iter_children() do
    if child:named() and child:type() ~= "comment" then
      local kind = child:type()
      if not title and (kind == "string" or kind == "template_string") then
        local raw = ts.text(child, bufnr) or ""
        title = raw:sub(2, #raw - 1)
      elseif FUNCTION_TYPES[kind] then
        has_body = true
      end
    end
  end
  return title, has_body
end

---@param bufnr integer
---@return TestStory.Node|nil root
---@return string|nil err
function M.parse(bufnr)
  local lang = language_for(bufnr)
  if not lang then
    return nil, "could not determine tree-sitter language for buffer"
  end

  local matches, err = ts.matches(bufnr, lang, QUERY)
  if not matches then
    return nil, err
  end

  local nodes = {}
  for _, captures in ipairs(matches) do
    local keyword, modifiers = resolve_callee(captures.callee, bufnr)
    local kind = keyword
      and (GROUP_KEYWORDS[keyword] and "group" or (EXAMPLE_KEYWORDS[keyword] and "example" or nil))
    if kind then
      local title, has_body = inspect_arguments(captures.args, bufnr)
      -- `test.todo("...")` has no callback, so a title alone is enough proof
      -- that this call is part of the spec rather than, say, a helper.
      if title or has_body then
        local pending = keyword:sub(1, 1) == "x"
        for _, modifier in ipairs(modifiers) do
          pending = pending or PENDING_MODIFIERS[modifier] or false
        end
        local srow, scol, erow, ecol = captures.call:range()
        table.insert(
          nodes,
          node.new({
            kind = kind,
            keyword = #modifiers > 0 and (keyword .. "." .. table.concat(modifiers, ".")) or keyword,
            title = title or ts.oneline(ts.text(captures.callee, bufnr)),
            pending = pending,
            range = { srow, scol, erow, ecol },
          })
        )
      end
    end
  end

  return node.build_tree(nodes)
end

return M
