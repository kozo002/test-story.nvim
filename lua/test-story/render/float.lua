local config = require("test-story.config")

local api = vim.api

local M = {}

local ns = api.nvim_create_namespace("test-story")

---@class TestStory.State
---@field win integer|nil
---@field buf integer|nil
---@field source_buf integer|nil
---@field source_win integer|nil
---@field line_map table<integer, TestStory.Node>
local state = {
  win = nil,
  buf = nil,
  source_buf = nil,
  source_win = nil,
  line_map = {},
}

---@return boolean
function M.is_open()
  return state.win ~= nil and api.nvim_win_is_valid(state.win)
end

---@return integer|nil
function M.source_buf()
  if state.source_buf and api.nvim_buf_is_valid(state.source_buf) then
    return state.source_buf
  end
  return nil
end

function M.close()
  if M.is_open() then
    api.nvim_win_close(state.win, true)
  end
  if state.buf and api.nvim_buf_is_valid(state.buf) then
    api.nvim_buf_delete(state.buf, { force = true })
  end
  state.win, state.buf, state.line_map = nil, nil, {}
end

---@param lines string[]
---@param cfg TestStory.Config
---@return integer width, integer height
local function dimensions(lines, cfg)
  local w = cfg.window
  local target_width = w.width <= 1 and math.floor(vim.o.columns * w.width) or w.width
  local target_height = w.height <= 1 and math.floor(vim.o.lines * w.height) or w.height

  local content_width = 0
  for _, line in ipairs(lines) do
    content_width = math.max(content_width, vim.fn.strdisplaywidth(line))
  end

  local max_width = math.max(1, math.min(w.max_width, target_width, vim.o.columns - 4))
  local width = math.min(math.max(content_width + 2, w.min_width), max_width)
  local height = math.max(1, math.min(#lines, target_height, vim.o.lines - 6))

  return width, height
end

---Move the cursor to the source location of the node under the cursor.
local function jump()
  local cfg = config.get()
  local node = state.line_map[api.nvim_win_get_cursor(state.win)[1]]
  if not node then
    return
  end

  local source_win, source_buf = state.source_win, state.source_buf
  if cfg.auto_close_on_jump then
    M.close()
  end

  if source_win and api.nvim_win_is_valid(source_win) then
    api.nvim_set_current_win(source_win)
  elseif source_buf and api.nvim_buf_is_valid(source_buf) then
    api.nvim_set_current_buf(source_buf)
  else
    return
  end

  api.nvim_win_set_cursor(0, { node.range[1] + 1, node.range[2] })
  vim.cmd("normal! zz")
end

---@param buf integer
---@param cfg TestStory.Config
local function apply_keymaps(buf, cfg)
  local actions = {
    close = M.close,
    jump = jump,
    refresh = function()
      require("test-story").refresh()
    end,
  }
  for action, handler in pairs(actions) do
    for _, lhs in ipairs(cfg.keymaps[action] or {}) do
      vim.keymap.set("n", lhs, handler, { buffer = buf, nowait = true, silent = true, desc = "test-story: " .. action })
    end
  end
end

---@param rendered TestStory.Rendered
---@param opts { source_buf: integer, source_win: integer|nil, title: string|nil }
function M.open(rendered, opts)
  local cfg = config.get()
  M.close()

  local buf = api.nvim_create_buf(false, true)
  api.nvim_buf_set_lines(buf, 0, -1, false, rendered.lines)
  for _, hl in ipairs(rendered.highlights) do
    api.nvim_buf_set_extmark(buf, ns, hl.line, hl.col_start, {
      end_col = hl.col_end == -1 and #rendered.lines[hl.line + 1] or hl.col_end,
      hl_group = hl.group,
    })
  end

  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "teststory"
  vim.bo[buf].bufhidden = "wipe"

  local width, height = dimensions(rendered.lines, cfg)
  local win = api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(0, math.floor((vim.o.lines - height) / 2) - 1),
    col = math.floor((vim.o.columns - width) / 2),
    style = "minimal",
    border = cfg.window.border,
    title = opts.title or cfg.window.title,
    title_pos = cfg.window.title_pos,
  })

  vim.wo[win].cursorline = true
  vim.wo[win].wrap = false
  vim.wo[win].winblend = cfg.window.winblend

  state.win = win
  state.buf = buf
  state.source_buf = opts.source_buf
  state.source_win = opts.source_win
  state.line_map = rendered.line_map

  apply_keymaps(buf, cfg)

  api.nvim_create_autocmd("WinClosed", {
    pattern = tostring(win),
    once = true,
    callback = function()
      state.win, state.buf, state.line_map = nil, nil, {}
    end,
  })
end

return M
