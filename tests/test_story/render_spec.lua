local config = require("test-story.config")
local lines = require("test-story.render.lines")
local node = require("test-story.core.node")

describe("renderer", function()
  local root

  before_each(function()
    config.setup()
    root = node.build_tree({
      node.new({ kind = "group", keyword = "describe", title = "UserService", range = { 0, 0, 10, 3 } }),
      node.new({ kind = "group", keyword = "context", title = "when valid", range = { 1, 2, 8, 5 } }),
      node.new({ kind = "example", keyword = "it", title = "creates a user", range = { 2, 4, 4, 7 } }),
      node.new({ kind = "example", keyword = "xit", title = "sends mail", pending = true, range = { 5, 4, 7, 7 } }),
    })
  end)

  it("indents children and counts examples per group", function()
    local rendered = lines.render(root, config.get(), nil)

    assert.same({
      "▾ UserService  (2)",
      "  ▾ when valid  (2)",
      "    • creates a user",
      "    ○ sends mail",
    }, rendered.lines)
  end)

  it("maps every rendered line back to its node", function()
    local rendered = lines.render(root, config.get(), nil)

    assert.equal("UserService", rendered.line_map[1].title)
    assert.equal("sends mail", rendered.line_map[4].title)
  end)

  it("offsets the line map when the source path header is shown", function()
    local rendered = lines.render(root, config.get(), "spec/user_service_spec.rb")

    assert.equal("spec/user_service_spec.rb", rendered.lines[1])
    assert.equal("", rendered.lines[2])
    assert.equal("UserService", rendered.line_map[3].title)
  end)

  it("highlights pending examples differently", function()
    local rendered = lines.render(root, config.get(), nil)
    local groups = {}
    for _, hl in ipairs(rendered.highlights) do
      if hl.line == 3 then
        table.insert(groups, hl.group)
      end
    end

    assert.same({ "TestStoryPendingIcon", "TestStoryPending" }, groups)
  end)
end)

describe("config", function()
  it("replaces keymap lists instead of merging them by index", function()
    local cfg = config.setup({ keymaps = { close = { "<C-c>" } } })

    assert.same({ "<C-c>" }, cfg.keymaps.close)
    assert.same({ "<CR>", "o" }, cfg.keymaps.jump)
    config.setup()
  end)

  it("accepts a bare string for a keymap", function()
    local cfg = config.setup({ keymaps = { refresh = "gr" } })

    assert.same({ "gr" }, cfg.keymaps.refresh)
    config.setup()
  end)
end)
