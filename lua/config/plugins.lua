-- Plugins are managed by the built-in vim.pack (Neovim 0.12+).
-- Update with :lua vim.pack.update()

-- Globals read by plugins at load time
local clang_format_py = vim.fs.joinpath(vim.env.HOME, "llvm/clang/tools/clang-format/clang-format.py")
vim.g.fmtv_clang_format_py = clang_format_py
vim.g.fmtv_no_mappings = 1
vim.g.focus_use_default_mapping = 0
vim.g.vimtex_compiler_latexmk = { aux_dir = ".build" }

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh("lervag/vimtex"),
  gh("tpope/vim-fugitive"),
  gh("nvim-tree/nvim-tree.lua"),
  gh("hdelan/offload-explorer.vim"),
  gh("frasercrmck/formative.vim"),
  gh("zivyangll/git-blame.vim"),
  { src = gh("neoclide/coc.nvim"), version = "release" },
  gh("benknoble/vim-synstax"),
  gh("brgmnn/vim-opencl"),
  gh("rhysd/vim-llvm"),
  gh("nvim-tree/nvim-web-devicons"),
  gh("lifepillar/vim-solarized8"),
  gh("merlinrebrovic/focus.vim"),
  gh("lewis6991/gitsigns.nvim"),
  gh("romgrk/barbar.nvim"),
  gh("airblade/vim-gitgutter"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("nvim-treesitter/nvim-treesitter-context"),
  gh("Scuilion/markdown-drawer"),
})

require("nvim-tree").setup({
  actions = {
    open_file = {
      window_picker = { enable = false },
    },
  },
  sort_by = "case_sensitive",
  view = { width = 30 },
  renderer = { group_empty = true },
  filters = { dotfiles = true },
})

require("treesitter-context").setup({
  enable = true,
  multiwindow = true,
  max_lines = 0, -- <= 0 means no limit
  min_window_height = 0, -- <= 0 means no limit
  line_numbers = true,
  multiline_threshold = 20, -- Max lines to show for a single context
  trim_scope = "outer", -- 'inner' | 'outer'
  mode = "cursor", -- 'cursor' | 'topline'
  zindex = 20,
})

-- Return the clang-format script path for keymaps
return { clang_format_py = clang_format_py }
