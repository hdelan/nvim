local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

-- Open nvim-tree when started without file arguments
autocmd("VimEnter", {
  group = augroup,
  callback = function()
    if vim.fn.argc() == 0 then
      vim.cmd("NvimTreeOpen")
    end
  end,
})

-- Keep coc off in markdown buffers (only those, unlike a global :CocDisable)
autocmd({ "BufNewFile", "BufReadPre" }, {
  group = augroup,
  pattern = { "*.md", "*.markdown" },
  callback = function() vim.b.coc_enabled = 0 end,
})

-- Highlight status symbols (✓ ✗ ∙ →). Re-applied on colorscheme change,
-- since :colorscheme clears custom highlight groups.
local function set_symbol_hl()
  vim.api.nvim_set_hl(0, "TickHighlight", { ctermfg = "darkgreen", fg = "#ff0000" })
  vim.api.nvim_set_hl(0, "XHighlight", { ctermfg = "red", fg = "#ff0000" })
  vim.api.nvim_set_hl(0, "DotHighlight", { ctermfg = "darkblue", fg = "#ff0000" })
end

autocmd("ColorScheme", { group = augroup, callback = set_symbol_hl })

autocmd({ "VimEnter", "WinNew" }, {
  group = augroup,
  callback = function()
    if vim.w.symbol_matches then
      return
    end
    vim.w.symbol_matches = {
      vim.fn.matchadd("TickHighlight", "✓"),
      vim.fn.matchadd("XHighlight", "✗"),
      vim.fn.matchadd("DotHighlight", [[∙\|→]]),
    }
  end,
})
