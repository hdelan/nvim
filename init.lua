-- Cache compiled Lua modules (faster require, noticeably so on Windows)
vim.loader.enable()

-- Disable netrw at the very start (nvim-tree replaces it)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.platform")
require("config.options")
require("config.plugins")
require("config.lsp")
require("config.keymaps")
require("config.autocmds")

vim.cmd.colorscheme("solarized8_flat")

print("(>^.^<)")
