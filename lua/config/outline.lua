-- Markdown outline: a toggleable side panel listing the file's headings.
--
--   <leader>o   toggle the panel (from a markdown buffer or the panel itself)
--   <CR> / o    jump to the heading (focus goes back to the file)
--   p           preview: jump, but stay in the panel
--   q           close
--
-- Understands ATX (# Heading) and setext (Heading + === / --- underline)
-- headings and skips fenced code blocks. The panel follows the cursor
-- (highlights the current section) and refreshes as the file changes.

local M = {}

local st = { win = nil, buf = nil, src = nil, items = {} }
local ns = vim.api.nvim_create_namespace("md_outline")
local group = vim.api.nvim_create_augroup("MdOutline", { clear = true })
local level_hl = { "Title", "Statement", "Identifier", "Type", "Constant", "Special" }

-- Headings of a buffer as { lnum, level, text }.
function M.headings(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local items, fence = {}, nil
  for i, line in ipairs(lines) do
    local f = line:match("^%s*(```+)") or line:match("^%s*(~~~+)")
    if fence then
      if f and f:sub(1, 1) == fence:sub(1, 1) and #f >= #fence then fence = nil end
    elseif f then
      fence = f
    else
      local hashes, text = line:match("^ ? ? ?(#+)%s+(.-)%s*#*%s*$")
      local uind = line:match("^(%s*)=+%s*$") or line:match("^(%s*)%-%-+%s*$")
      if hashes and #hashes <= 6 then
        items[#items + 1] = { lnum = i, level = #hashes, depth = #hashes, text = text }
      elseif uind and i > 1 then
        -- Setext underline (=== level 1, --- level 2) under a text line.
        -- Unlike strict markdown, indented ones count too (journal-style
        -- notes nest them under a date); they nest one level per 4 spaces.
        local prev = lines[i - 1]
        local last = items[#items]
        local mind, marker = prev:match("^(%s*)([-*+]%s+)")
        if not marker then mind, marker = prev:match("^(%s*)(%d+[.)]%s+)") end
        local tind, ptext = prev:match("^(%s*)(.-)%s*$")
        if marker then
          -- "- item" + underline is only a heading if the underline sits
          -- inside the item (indented past the marker)
          if #uind <= #mind then ptext = nil
          else tind, ptext = mind .. string.rep(" ", #marker), prev:sub(#mind + #marker + 1) end
        end
        if ptext and ptext ~= ""
          and not (last and last.lnum == i - 1)
          and not ptext:match("^[>|#]") and not ptext:match("^[=-]+$") then
          local level = line:find("=") and 1 or 2
          local depth = math.min(level + math.floor(#tind / 4), 6)
          items[#items + 1] = { lnum = i - 1, level = level, depth = depth, text = vim.trim(ptext) }
        end
      end
    end
  end
  return items
end

local function valid_win(w) return w and vim.api.nvim_win_is_valid(w) end
local function is_open() return valid_win(st.win) and vim.api.nvim_win_get_buf(st.win) == st.buf end

-- A window showing the source buffer (preferring the last one used).
local function src_win()
  if not (st.src and vim.api.nvim_buf_is_valid(st.src)) then return nil end
  local prev = vim.fn.win_getid(vim.fn.winnr("#"))
  if prev ~= 0 and prev ~= st.win and vim.api.nvim_win_get_buf(prev) == st.src then return prev end
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if w ~= st.win and vim.api.nvim_win_get_buf(w) == st.src then return w end
  end
end

-- Highlight (and move the panel cursor to) the section containing `lnum`.
local function sync_cursor(lnum)
  if not is_open() or #st.items == 0 then return end
  local idx = 1
  for i, it in ipairs(st.items) do
    if it.lnum <= lnum then idx = i else break end
  end
  vim.api.nvim_win_set_cursor(st.win, { idx, 0 })
end

local function render()
  if not is_open() then return end
  local src_ok = st.src and vim.api.nvim_buf_is_valid(st.src)
  st.items = src_ok and M.headings(st.src) or {}
  local lines = {}
  for i, it in ipairs(st.items) do
    lines[i] = string.rep("  ", it.depth - 1) .. it.text
  end
  if #lines == 0 then lines = { "  (no headings)" } end
  vim.bo[st.buf].modifiable = true
  vim.api.nvim_buf_set_lines(st.buf, 0, -1, false, lines)
  vim.bo[st.buf].modifiable = false
  vim.api.nvim_buf_clear_namespace(st.buf, ns, 0, -1)
  for i, it in ipairs(st.items) do
    vim.api.nvim_buf_set_extmark(st.buf, ns, i - 1, 0, {
      end_col = #lines[i], hl_group = level_hl[math.min(it.depth, #level_hl)],
    })
  end
  local name = src_ok and vim.fn.fnamemodify(vim.api.nvim_buf_get_name(st.src), ":t") or ""
  vim.wo[st.win].statusline = "%#Title# Outline%* " .. name .. " (" .. #st.items .. ")"
  local w = src_win()
  if w then sync_cursor(vim.api.nvim_win_get_cursor(w)[1]) end
end

local function jump(stay)
  local it = st.items[vim.api.nvim_win_get_cursor(st.win)[1]]
  local w = src_win()
  if not (it and w) then return end
  vim.api.nvim_win_set_cursor(w, { it.lnum, 0 })
  vim.api.nvim_win_call(w, function() vim.cmd("normal! zt") end)
  if not stay then vim.api.nvim_set_current_win(w) end
end

function M.close()
  if valid_win(st.win) then
    -- don't leave the tab empty if the panel is all that's left
    if #vim.api.nvim_tabpage_list_wins(0) > 1 then vim.api.nvim_win_close(st.win, true) end
  end
  st.win = nil
  vim.api.nvim_clear_autocmds({ group = group })
end

function M.open()
  st.src = vim.api.nvim_get_current_buf()
  local width = 36
  vim.cmd("botright vsplit")
  st.win = vim.api.nvim_get_current_win()
  if not (st.buf and vim.api.nvim_buf_is_valid(st.buf)) then
    st.buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_name(st.buf, "md-outline")
    vim.bo[st.buf].filetype = "mdoutline"
    vim.bo[st.buf].bufhidden = "hide"
    local o = { buffer = st.buf, silent = true, nowait = true }
    vim.keymap.set("n", "<CR>", function() jump(false) end, o)
    vim.keymap.set("n", "o", function() jump(false) end, o)
    vim.keymap.set("n", "<2-LeftMouse>", function() jump(false) end, o)
    vim.keymap.set("n", "p", function() jump(true) end, o)
    vim.keymap.set("n", "q", M.close, o)
    vim.keymap.set("n", "<leader>o", M.close, o)
  end
  vim.api.nvim_win_set_buf(st.win, st.buf)
  vim.api.nvim_win_set_width(st.win, width)
  for k, v in pairs({
    number = false, relativenumber = false, signcolumn = "no", foldcolumn = "0",
    list = false, wrap = false, spell = false, colorcolumn = "", cursorline = true,
    winfixwidth = true, winfixbuf = true,
  }) do
    vim.wo[st.win][k] = v
  end

  -- Keep the panel in step with the source buffer.
  vim.api.nvim_create_autocmd({ "TextChanged", "InsertLeave", "BufWritePost" }, {
    group = group,
    callback = function(ev) if ev.buf == st.src then render() end end,
  })
  vim.api.nvim_create_autocmd("CursorMoved", {
    group = group,
    callback = function(ev)
      if ev.buf == st.src then sync_cursor(vim.api.nvim_win_get_cursor(0)[1]) end
    end,
  })
  -- Follow whichever markdown buffer is in front.
  vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function(ev)
      if ev.buf ~= st.buf and ev.buf ~= st.src and vim.bo[ev.buf].filetype == "markdown"
        and vim.bo[ev.buf].buftype == "" then
        st.src = ev.buf
        render()
      end
    end,
  })
  -- :q in the last file window also closes the panel, so nvim can exit.
  vim.api.nvim_create_autocmd("QuitPre", {
    group = group,
    callback = function()
      local cur = vim.api.nvim_get_current_win()
      if cur == st.win then return end
      local others = vim.tbl_filter(function(w)
        return w ~= cur and w ~= st.win and vim.api.nvim_win_get_config(w).relative == ""
      end, vim.api.nvim_tabpage_list_wins(0))
      if #others == 0 and valid_win(st.win) then vim.api.nvim_win_close(st.win, true) end
    end,
  })
  vim.api.nvim_create_autocmd("WinClosed", {
    group = group,
    callback = function(ev)
      if tonumber(ev.match) == st.win then
        st.win = nil
        vim.api.nvim_clear_autocmds({ group = group })
      end
    end,
  })

  render()
end

function M.toggle()
  if is_open() then
    M.close()
  else
    M.open()
  end
end

return M
