local root = vim.fn.fnamemodify(".tests", ":p")

vim.env.XDG_CONFIG_HOME = root .. "config"
vim.env.XDG_DATA_HOME = root .. "data"
vim.env.XDG_STATE_HOME = root .. "state"
vim.env.XDG_CACHE_HOME = root .. "cache"

vim.opt.packpath:append(root .. "site")
vim.opt.runtimepath:prepend(vim.fn.getcwd())

vim.opt.swapfile = false

require("test-story").setup()
