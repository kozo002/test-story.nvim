local node_util = require("test-story.core.node")

local M = {}

---@class TestStory.Highlight
---@field line integer 0-indexed line
---@field col_start integer byte column
---@field col_end integer byte column, -1 for end of line
---@field group string

---@class TestStory.Rendered
---@field lines string[]
---@field highlights TestStory.Highlight[]
---@field line_map table<integer, TestStory.Node> 1-indexed line -> node

---@param node TestStory.Node
---@param cfg TestStory.Config
---@return string icon, string icon_hl, string text_hl
local function style_for(node, cfg)
  if node.pending then
    return cfg.icons.pending, "TestStoryPendingIcon", "TestStoryPending"
  elseif node.kind == "group" then
    return cfg.icons.group, "TestStoryGroupIcon", "TestStoryGroup"
  end
  return cfg.icons.example, "TestStoryExampleIcon", "TestStoryExample"
end

---@param root TestStory.Node
---@param cfg TestStory.Config
---@param source_path string|nil
---@return TestStory.Rendered
function M.render(root, cfg, source_path)
  local lines, highlights, line_map = {}, {}, {}

  if cfg.show_source_path and source_path and source_path ~= "" then
    table.insert(lines, source_path)
    table.insert(highlights, { line = 0, col_start = 0, col_end = -1, group = "TestStoryPath" })
    table.insert(lines, "")
  end

  local function walk(node, depth)
    for _, child in ipairs(node.children) do
      local indent = string.rep(cfg.indent, depth)
      local icon, icon_hl, text_hl = style_for(child, cfg)
      local text = indent .. icon .. " " .. child.title

      local suffix = ""
      if child.kind == "group" then
        local count = node_util.count_examples(child)
        if count > 0 then
          suffix = string.format("  (%d)", count)
        end
      end

      table.insert(lines, text .. suffix)
      local line = #lines - 1
      table.insert(highlights, {
        line = line,
        col_start = #indent,
        col_end = #indent + #icon,
        group = icon_hl,
      })
      table.insert(highlights, {
        line = line,
        col_start = #indent + #icon + 1,
        col_end = #text,
        group = text_hl,
      })
      if suffix ~= "" then
        table.insert(highlights, {
          line = line,
          col_start = #text,
          col_end = -1,
          group = "TestStoryCount",
        })
      end
      line_map[#lines] = child

      walk(child, depth + 1)
    end
  end

  walk(root, 0)

  return { lines = lines, highlights = highlights, line_map = line_map }
end

return M
