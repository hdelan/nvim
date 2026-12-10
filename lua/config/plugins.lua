-- Plugins are managed by the built-in vim.pack (Neovim 0.12+).
-- Update with :lua vim.pack.update()

-- Globals read by plugins at load time
vim.g.fmtv_clang_format_py = require("config.platform").clang_format_py
vim.g.fmtv_no_mappings = 1
vim.g.focus_use_default_mapping = 0
vim.g.vimtex_compiler_latexmk = { aux_dir = ".build" }
-- coc's plugin file spawns its node server synchronously (~450 ms on Windows);
-- autocmds.lua starts it on the first non-markdown file instead.
vim.g.coc_start_at_startup = 0
-- vim-markdown's foldexpr runs over every line on load (~170 ms for a 4k-line
-- file) even with foldenable off, which is how folds are used here.
vim.g.vim_markdown_folding_disabled = 1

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
  gh("sindrets/diffview.nvim"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("nvim-treesitter/nvim-treesitter-context"),
  gh("Scuilion/markdown-drawer"),
  gh("preservim/vim-markdown"),
  gh("kbenzie/vim-spirv"),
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

-- Git hunks in the sign column (replaces vim-gitgutter)
require("gitsigns").setup()

-- Side-by-side diffs and file history (:DiffviewOpen, :DiffviewFileHistory)
require("diffview").setup({ enhanced_diff_hl = true })
