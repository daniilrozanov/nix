vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.treesitter.language.register("json5", "jsonc")

require "gui"
require "keymaps"
require "autocmds"
require "options"
require "terminal"
require "lsp"
require "plugins"
