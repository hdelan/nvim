-- Native LSP client (replaces coc.nvim + coc-clangd/coc-cmake).
-- A server is enabled only if its executable is on PATH, so machines
-- without it skip it quietly. :checkhealth vim.lsp shows what is running.

local servers = {
  -- clangd finds compile_commands.json in the file's parent dirs and in a
  -- build/ subdirectory of each, e.g. D:\gfxcompiler\build.
  clangd = {
    cmd = { "clangd" },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", ".git" },
  },
  -- pip install cmake-language-server (into the venv, or anywhere on PATH)
  cmake = {
    cmd = { "cmake-language-server" },
    filetypes = { "cmake" },
    root_markers = { "CMakePresets.json", "CMakeLists.txt", ".git" },
    init_options = { buildDirectory = "build" },
  },
}

for name, cfg in pairs(servers) do
  vim.lsp.config(name, cfg)
  if vim.fn.executable(cfg.cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.opt.completeopt = { "menuone", "noselect", "popup", "fuzzy" }

vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { current_line = true }, -- message only on the cursor line
  float = { border = "rounded", source = "if_many" },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLsp", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if client and client:supports_method("textDocument/completion") then
      -- Completion menu pops up as you type (on the server's trigger chars)
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
  end,
})
