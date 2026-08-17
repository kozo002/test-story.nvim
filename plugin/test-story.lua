if vim.g.loaded_test_story then
  return
end
vim.g.loaded_test_story = true

require("test-story.render.highlight").setup()

local command = vim.api.nvim_create_user_command

command("TestStory", function()
  require("test-story").open()
end, { desc = "Visualise the test cases in the current buffer" })

command("TestStoryToggle", function()
  require("test-story").toggle()
end, { desc = "Toggle the test story window" })

command("TestStoryClose", function()
  require("test-story").close()
end, { desc = "Close the test story window" })
