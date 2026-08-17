TESTS_DIR := .tests
DEPS_DIR  := $(TESTS_DIR)/site/pack/deps/start
PARSERS   := ruby typescript javascript tsx

.PHONY: all deps test lint format format-check clean

all: lint test

$(DEPS_DIR)/plenary.nvim:
	@mkdir -p $(DEPS_DIR)
	git clone --depth 1 https://github.com/nvim-lua/plenary.nvim $@

$(DEPS_DIR)/nvim-treesitter:
	@mkdir -p $(DEPS_DIR)
	git clone --depth 1 --branch master https://github.com/nvim-treesitter/nvim-treesitter $@

deps: $(DEPS_DIR)/plenary.nvim $(DEPS_DIR)/nvim-treesitter
	nvim --headless -u tests/minimal_init.lua -c "TSUpdateSync $(PARSERS)" -c "qa!"

test: deps
	nvim --headless -u tests/minimal_init.lua \
		-c "PlenaryBustedDirectory tests/test_story { minimal_init = 'tests/minimal_init.lua' }"

lint:
	luacheck lua tests plugin

format:
	stylua lua tests plugin

format-check:
	stylua --check lua tests plugin

clean:
	rm -rf $(TESTS_DIR)
