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
  -- OpenCL C (.cl) gets its own clangd with OpenCL 3.0 and the optional
  -- features SYCL device code relies on (clang's default is OpenCL 1.2,
  -- which rejects e.g. unqualified generic pointers). It always uses these
  -- flags: --compile-commands-dir points at an empty dir, because a project's
  -- compile_commands.json would otherwise give .cl files flags borrowed from
  -- its C++ files. A project .clangd (CompileFlags: Add/Remove) still applies.
  clangd_opencl = {
    cmd = { "clangd", "--compile-commands-dir=" .. vim.fs.joinpath(vim.fn.stdpath("cache"), "clangd-opencl-nocdb") },
    filetypes = { "opencl" },
    root_markers = { ".clangd", ".git" },
    init_options = {
      fallbackFlags = {
        "-cl-std=CL3.0",
        "-Xclang", "-cl-ext=" .. table.concat({
          "+__opencl_c_generic_address_space",
          "+__opencl_c_program_scope_global_variables",
          "+__opencl_c_fp64", "+cl_khr_fp64", "+cl_khr_fp16",
          "+cl_khr_int64_base_atomics", "+cl_khr_int64_extended_atomics",
          "+__opencl_c_atomic_order_acq_rel", "+__opencl_c_atomic_order_seq_cst",
          "+__opencl_c_atomic_scope_device", "+__opencl_c_atomic_scope_all_devices",
          "+__opencl_c_subgroups", "+cl_khr_subgroups",
          "+__opencl_c_work_group_collective_functions",
          "+cl_khr_subgroup_extended_types", "+cl_khr_subgroup_non_uniform_vote",
          "+cl_khr_subgroup_ballot", "+cl_khr_subgroup_non_uniform_arithmetic",
          "+cl_khr_subgroup_shuffle", "+cl_khr_subgroup_shuffle_relative",
          "+cl_khr_subgroup_clustered_reduce",
          "+__opencl_c_images", "+__opencl_c_read_write_images",
          "+__opencl_c_3d_image_writes", "+cl_khr_3d_image_writes",
        }, ","),
      },
    },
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
    if name == "clangd_opencl" then -- clangd ignores the flag if the dir is missing
      vim.fn.mkdir(vim.fs.joinpath(vim.fn.stdpath("cache"), "clangd-opencl-nocdb"), "p")
    end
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
