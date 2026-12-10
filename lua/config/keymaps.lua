local map = vim.keymap.set
local s = { silent = true }

-- Formative / clang-format
local clang_format_py = vim.fn.fnameescape(require("config.platform").clang_format_py)
map("n", "<C-I>", "<Cmd>py3f " .. clang_format_py .. "<CR>")
map("i", "<C-I>", "<C-o><Cmd>py3f " .. clang_format_py .. "<CR>")
map("n", "<leader>kk", "<Plug>FormativeLine", { remap = true })
map("n", "<leader>ka", "<Plug>FormativeFile", { remap = true })
map("v", "<leader>k", "<Plug>FormativeVis", { remap = true })

-- Git blame
map("n", "<leader>s", "<Cmd>call gitblame#echo()<CR>", s)

-- Fix the previous spelling mistake
map("i", "<leader><C-l>", "<C-g>u<Esc>[s1z=`]a<C-g>u", s)

-- Nvim config
-- Open init.lua in a vertical split and load the other config files as
-- buffers, so <Tab>/<S-Tab> cycles through them
local function edit_config()
  vim.cmd.vsplit(vim.env.MYVIMRC)
  local lua_dir = vim.fs.joinpath(vim.fn.stdpath("config"), "lua")
  for _, file in ipairs(vim.fn.globpath(lua_dir, "**/*.lua", false, true)) do
    vim.cmd.badd(vim.fn.fnameescape(file))
  end
end

map("n", "<leader>ev", edit_config, { desc = "Edit config files" })
map("n", "<leader>sv", "<Cmd>source $MYVIMRC<CR>", s)

-- Git: hunks (gitsigns) and diffs (diffview)
map("n", "<leader>ph", "<Cmd>Gitsigns preview_hunk_inline<CR>", s)
map("n", "]h", "<Cmd>Gitsigns nav_hunk next<CR>", s)
map("n", "[h", "<Cmd>Gitsigns nav_hunk prev<CR>", s)
map("n", "<leader>dv", "<Cmd>DiffviewOpen<CR>", s)
map("n", "<leader>dc", "<Cmd>DiffviewClose<CR>", s)
map("n", "<leader>dh", "<Cmd>DiffviewFileHistory %<CR>", s)

-- LSP (see lsp.lua). Neovim's defaults also apply: K hover, grn rename,
-- gra code action, grr references, gri implementation, [d / ]d diagnostics.
map("n", "<leader>gg", vim.lsp.buf.implementation, s)
map("n", "<leader>gt", vim.lsp.buf.type_definition, s)
map("n", "<leader>gc", vim.lsp.buf.definition, s)
map("n", "<leader>gr", vim.lsp.buf.references, s)
-- Apply the fix-it for the diagnostic here (asks if there are several)
map("n", "<leader>fi", function()
  vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
end, s)

-- <Tab>: next completion item, else LSP completion after a word, else a Tab.
local function check_backspace()
  local col = vim.fn.col(".") - 1
  return col == 0 or vim.fn.getline("."):sub(col, col):match("%s") ~= nil
end

map("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then
    return "<C-n>"
  elseif check_backspace()
    or #vim.lsp.get_clients({ bufnr = 0, method = "textDocument/completion" }) == 0 then
    return "<Tab>"
  end
  vim.schedule(vim.lsp.completion.get)
  return ""
end, { silent = true, expr = true })
map("i", "<S-Tab>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<S-Tab>"
end, { silent = true, expr = true })

-- NvimTree
map("n", "<leader>tt", "<Cmd>NvimTreeOpen<CR>", s)
map("n", "<leader>ts", "<Cmd>NvimTreeOpen<CR>", s)
map("n", "<leader>n", "<Cmd>NvimTreeFocus<CR>", s)
map("n", "<leader>tf", "<Cmd>NvimTreeFindFile<CR>", s)

-- Digraphs
map("i", "<leader>bb", "<C-k>Sb", s)
map("i", "<leader>yy", "<C-k>OK", s)
map("i", "<leader>xx", "<C-k>XX", s)

-- Windows and buffers
map("n", "<leader>w", "<C-w>", s)
map("n", "<leader><leader>", "<C-w>", s)
map("", "<Tab>", "<Cmd>bnext<CR>")
map("", "<S-Tab>", "<Cmd>bprevious<CR>")
map("n", "<leader>qq", "<Cmd>quit<CR>", s)
map("n", "<leader>wq", "<Cmd>wq<CR>", s)

-- Focus
map("n", "<leader>ff", "<Plug>FocusModeToggle", { silent = true, remap = true })

-- General
map("n", "<leader>sw", "<Cmd>set wrap<CR>", s)
map("n", "<leader>nw", "<Cmd>set nowrap<CR>", s)
map("n", "<leader>sn", "<Cmd>set number<CR>", s)
map("n", "<leader>nn", "<Cmd>set nonumber<CR>", s)
map("n", "<leader>jj", "<Cmd>edit ~/.local/journal.md<CR>", s)
map("n", "<leader>sm", "<Cmd>set mouse=a<CR>", s)
map("n", "<leader>nm", "<Cmd>set mouse=<CR>", s)
map("n", "<leader>ww", [[<Cmd>%s/\s\+$//e<CR>]], s)
map("n", "<leader>cr", [[<Cmd>%s/\r//ge<CR>]], s)

-- Terminal
map("n", "<leader>tr", "<Cmd>terminal<CR>", s)
map("t", "<Esc>", [[<C-\><C-n>]], s)

-- Word count of the PDF compiled from the current file
local function pdf_word_count()
  local pdf = vim.fn.expand("%:r") .. ".pdf"
  if vim.fn.filereadable(pdf) == 0 then
    vim.notify("No PDF found: " .. pdf, vim.log.levels.WARN)
    return
  end
  local out = vim.system({ "pdftotext", pdf, "-" }, { text = true }):wait()
  local _, words = out.stdout:gsub("%S+", "")
  print("PDF words: " .. words)
end

map("n", "<leader>wp", pdf_word_count, { desc = "PDF word count" })

-- Markdown outline panel (lua/config/outline.lua), loaded on first use
vim.api.nvim_create_autocmd("FileType", {
  pattern = "markdown",
  callback = function(ev)
    map("n", "<leader>o", function() require("config.outline").toggle() end,
      { buffer = ev.buf, silent = true, desc = "Toggle markdown outline" })
  end,
})
