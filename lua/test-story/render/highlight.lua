local M = {}

local LINKS = {
  TestStoryPath = "Comment",
  TestStoryGroupIcon = "Delimiter",
  TestStoryGroup = "Title",
  TestStoryExampleIcon = "DiagnosticOk",
  TestStoryExample = "Normal",
  TestStoryPendingIcon = "DiagnosticWarn",
  TestStoryPending = "Comment",
  TestStoryKeyword = "Keyword",
  TestStoryCount = "Comment",
}

function M.setup()
  for group, link in pairs(LINKS) do
    vim.api.nvim_set_hl(0, group, { link = link, default = true })
  end
end

return M
