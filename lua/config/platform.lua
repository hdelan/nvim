-- Everything that differs between machines lives here, so the rest of the
-- config is identical on Windows (ARM64 laptop, x64 desktop), macOS and
-- Linux (WSL Ubuntu on the laptop).
local M = {}

M.is_win = vim.fn.has("win32") == 1
local exe = M.is_win and ".exe" or ""

-- Official Windows builds have their CI install prefix baked in and look for
-- the bundled treesitter parsers in C:/Program Files (x86)/nvim/lib/nvim
-- instead of next to nvim.exe. Point them at this install's own lib dir.
if M.is_win then
  vim.opt.rtp:remove("C:/Program Files (x86)/nvim/lib/nvim")
  local lib = vim.fn.fnamemodify(vim.v.progpath, ":h:h") .. "/lib/nvim"
  if vim.uv.fs_stat(lib) then
    vim.opt.rtp:append(lib)
  end
end

-- Python provider and clang-format come from a per-machine venv so every
-- machine has the same versions. Create or refresh it with :SetupPyVenv.
local venv = vim.fs.joinpath(vim.fn.stdpath("data"), "venv")
local venv_bin = vim.fs.joinpath(venv, M.is_win and "Scripts" or "bin")
local venv_python = vim.fs.joinpath(venv_bin, "python" .. exe)

if vim.uv.fs_stat(venv_python) then
  vim.g.python3_host_prog = venv_python
end
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

vim.api.nvim_create_user_command("SetupPyVenv", function()
  local python = M.is_win and "python" or "python3"
  local pkgs = { "install", "-q", "-U", "pynvim", "clang-format" }
  local function done(p)
    vim.schedule(function()
      vim.notify(p.code == 0 and "venv ready; restart nvim" or (p.stderr or "") .. (p.stdout or ""),
        p.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
    end)
  end
  local function fail(r)
    vim.schedule(function() vim.notify((r.stderr or "") .. (r.stdout or ""), vim.log.levels.ERROR) end)
  end
  vim.notify("Creating " .. venv .. " ...")
  vim.system({ python, "-m", "venv", venv }, {}, function(r)
    if r.code == 0 then
      return vim.system(vim.list_extend({ venv_python, "-m", "pip" }, pkgs), {}, done)
    end
    -- Debian/Ubuntu (incl. WSL) split ensurepip into python3.X-venv, which
    -- needs sudo to install. Make the venv without pip and fill it with the
    -- system/user pip instead (pip >= 22.3 for --python). The ensurepip
    -- error goes to stdout there.
    if not ((r.stderr or "") .. (r.stdout or "")):find("ensurepip") then return fail(r) end
    vim.system({ python, "-m", "venv", "--clear", "--without-pip", venv }, {}, function(r2)
      if r2.code ~= 0 then return fail(r2) end
      vim.system(vim.list_extend({ python, "-m", "pip", "--python", venv_python }, pkgs), {}, done)
    end)
  end)
end, { desc = "Create the Python venv for pynvim + clang-format" })

-- clang-format.py is vendored in the repo (from llvm-project
-- clang/tools/clang-format). Prefer a clang-format on PATH (e.g. the one a
-- project's toolchain ships), else the venv's.
M.clang_format_py = vim.fs.joinpath(vim.fn.stdpath("config"), "clang-format.py")
local cf = vim.fn.exepath("clang-format")
if cf == "" and vim.uv.fs_stat(vim.fs.joinpath(venv_bin, "clang-format" .. exe)) then
  cf = vim.fs.joinpath(venv_bin, "clang-format" .. exe)
end
if cf ~= "" then
  vim.g.clang_format_path = cf
end

return M
