std = "luajit"
cache = true

globals = {
  "vim",
}

read_globals = {
  -- plenary's busted harness
  "describe",
  "it",
  "before_each",
  "after_each",
  "assert",
}

-- Neovim's API tables are long; the default 120 already matches .stylua.toml.
max_line_length = 120

ignore = {
  "212", -- unused argument
  "631", -- line is too long (handled by max_line_length)
}

exclude_files = {
  ".tests/",
}
