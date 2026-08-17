local helpers = dofile(vim.fn.fnamemodify("tests/helpers.lua", ":p"))
local rspec = require("test-story.parsers.rspec")

describe("rspec parser", function()
  local root

  before_each(function()
    local bufnr = helpers.fixture("user_service_spec.rb", "ruby")
    local err
    root, err = rspec.parse(bufnr)
    assert.is_nil(err)
    assert.is_not_nil(root)
  end)

  it("nests the example groups by source range", function()
    assert.same({
      "group: UserService",
      "  group: #create",
      "    group: with valid attributes",
      "      example: creates a user",
      "      example: sends a confirmation email",
      "    group: with invalid attributes",
      "      example: is_expected.not_to be_valid",
      "      example: is not implemented yet",
      "  group: #destroy",
      "    example: removes the user",
    }, helpers.outline(root))
  end)

  it("ignores non-DSL blocks such as subject and let", function()
    for _, row in ipairs(helpers.flatten(root)) do
      assert.is_not.equal("subject", row.keyword)
      assert.is_not.equal("let", row.keyword)
    end
  end)

  it("marks x-prefixed examples as pending", function()
    local pending = vim.tbl_filter(function(row)
      return row.pending
    end, helpers.flatten(root))

    assert.equal(1, #pending)
    assert.equal("is not implemented yet", pending[1].title)
    assert.equal("xit", pending[1].keyword)
  end)

  it("describes one liner examples by their body", function()
    local rows = vim.tbl_filter(function(row)
      return row.title == "is_expected.not_to be_valid"
    end, helpers.flatten(root))

    assert.equal(1, #rows)
    assert.equal("example", rows[1].kind)
  end)
end)
