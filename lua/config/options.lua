-- Neovim already defaults to: filetype plugin indent on, mouse=a, autoindent,
-- and auto-detects termguicolors.
local o = vim.opt

o.number = true
o.splitright = true
o.list = true
o.wrap = false
o.matchpairs:append("<:>")
o.colorcolumn = "80"
o.background = "light"
o.foldenable = false

o.tabstop = 2
o.softtabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.smartindent = true

vim.filetype.add({
  extension = { ptx = "asm", clmetadata = "asm" },
  pattern = { [".*%.spv%.txt"] = "spirv" },
})
