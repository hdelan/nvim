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

-- Better diffs: histogram algorithm, finer line matching, hatched filler lines
o.diffopt = vim.tbl_filter(function(x) return not x:match("^linematch:") end, o.diffopt:get())
o.diffopt:append({ "algorithm:histogram", "linematch:60" })
o.fillchars:append({ diff = "╱" })

o.tabstop = 2
o.softtabstop = 2
o.shiftwidth = 2
o.expandtab = true
o.smartindent = true

vim.filetype.add({
  -- .cl is always OpenCL here (the built-in check picks Lisp unless a /* comment
  -- is in the first 4 lines)
  extension = { cl = "opencl", ptx = "asm", clmetadata = "asm" },
  pattern = { [".*%.spv%.txt"] = "spirv" },
})
