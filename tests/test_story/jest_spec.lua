local helpers = dofile(vim.fn.fnamemodify("tests/helpers.lua", ":p"))
local jest = require("test-story.parsers.jest")

describe("jest/vitest parser", function()
  local root

  before_each(function()
    local bufnr = helpers.fixture("user_service.test.ts", "typescript")
    local err
    root, err = jest.parse(bufnr)
    assert.is_nil(err)
    assert.is_not_nil(root)
  end)

  it("nests describe/it by source range", function()
    assert.same({
      "group: UserService",
      "  group: #create",
      "    example: creates a user",
      "    example: sends a confirmation email",
      "    group: with invalid attributes",
      "      example: rejects an empty name",
      "      example: rejects a duplicated email",
      "  group: #destroy",
      "    example: removes the user",
    }, helpers.outline(root))
  end)

  it("ignores hooks and assertions", function()
    for _, row in ipairs(helpers.flatten(root)) do
      assert.is_not.equal("beforeEach", row.keyword)
      assert.is_not.equal("expect", row.keyword)
    end
  end)

  it("marks .skip and .todo as pending", function()
    local pending = {}
    for _, row in ipairs(helpers.flatten(root)) do
      if row.pending then
        pending[row.title] = row.keyword
      end
    end

    assert.same({
      ["sends a confirmation email"] = "it.skip",
      ["rejects a duplicated email"] = "test.todo",
    }, pending)
  end)

  it("unwraps template literal titles", function()
    local titles = vim.tbl_map(function(row)
      return row.title
    end, helpers.flatten(root))

    assert.is_true(vim.tbl_contains(titles, "rejects an empty name"))
  end)
end)
