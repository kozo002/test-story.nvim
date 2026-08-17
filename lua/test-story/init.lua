local config = require("test-story.config")
local float = require("test-story.render.float")
local highlight = require("test-story.render.highlight")
local lines = require("test-story.render.lines")
local parsers = require("test-story.parsers")

local api = vim.api

local M = {}

---@param msg string
---@param level integer|nil
local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.INFO, { title = "test-story" })
end

---@param opts TestStory.Config|nil
function M.setup(opts)
  config.setup(opts)
  highlight.setup()
end

---Parse a buffer into a story tree without rendering it.
---@param bufnr integer|nil
---@return TestStory.Node|nil root
---@return string|nil err
function M.parse(bufnr)
  bufnr = bufnr or api.nvim_get_current_buf()
  local parser = parsers.for_buf(bufnr)
  if not parser then
    return nil, string.format("no parser registered for filetype '%s'", vim.bo[bufnr].filetype)
  end
  return parser.parse(bufnr)
end

---@param bufnr integer|nil
function M.open(bufnr)
  bufnr = bufnr or api.nvim_get_current_buf()
  local source_win = api.nvim_get_current_win()

  local root, err = M.parse(bufnr)
  if not root then
    notify(err or "failed to parse buffer", vim.log.levels.WARN)
    return
  end
  if #root.children == 0 then
    notify("no test cases found in this buffer", vim.log.levels.WARN)
    return
  end

  local path = vim.fn.fnamemodify(api.nvim_buf_get_name(bufnr), ":.")
  float.open(lines.render(root, config.get(), path), {
    source_buf = bufnr,
    source_win = source_win,
  })
end

function M.close()
  float.close()
end

function M.toggle()
  if float.is_open() then
    float.close()
  else
    M.open()
  end
end

---Re-parse the buffer the current story was built from and redraw.
function M.refresh()
  local source_buf = float.source_buf()
  if not source_buf then
    notify("nothing to refresh", vim.log.levels.WARN)
    return
  end
  float.close()
  M.open(source_buf)
end

return M
