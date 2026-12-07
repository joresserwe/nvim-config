local M = {}

local CLIPBOARD = "clipboard"

local function is_document(buf)
  return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
end

local function label(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  return name == "" and ("[No Name %d]"):format(buf) or vim.fn.fnamemodify(name, ":~:.")
end

local function clipboard_buf(filetype)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = filetype
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.fn.getreg("+", 1, true))
  pcall(vim.api.nvim_buf_set_name, buf, "[클립보드]")
  return buf
end

local function file_buf(path)
  local buf = vim.fn.bufadd(vim.fn.fnamemodify(path, ":p"))
  vim.fn.bufload(buf)
  vim.bo[buf].buflisted = true
  return buf
end

local function close_tabs()
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    if vim.t[tab].compare and #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(tab))
    end
  end
end

local group = vim.api.nvim_create_augroup("core_compare", {})

vim.api.nvim_create_autocmd("WinClosed", {
  group = group,
  callback = function(args)
    local win = tonumber(args.match)
    if not (win and vim.api.nvim_win_is_valid(win)) then return end
    local tab = vim.api.nvim_win_get_tabpage(win)
    if not vim.t[tab].compare then return end
    vim.t[tab].compare = nil
    vim.schedule(function()
      if not vim.api.nvim_tabpage_is_valid(tab) then return end
      if #vim.api.nvim_list_tabpages() > 1 then
        vim.cmd.tabclose(vim.api.nvim_tabpage_get_number(tab))
      else
        vim.cmd "diffoff!"
      end
    end)
  end,
})

-- ExitPre precedes the memo pad's VimLeavePre session save.
vim.api.nvim_create_autocmd("ExitPre", { group = group, callback = close_tabs })

local function open(left, right)
  vim.cmd "tab split"
  local left_win = vim.api.nvim_get_current_win()
  vim.cmd "rightbelow vsplit"
  local right_win = vim.api.nvim_get_current_win()
  vim.api.nvim_win_set_buf(right_win, right)
  vim.api.nvim_win_set_buf(left_win, left)
  for _, win in ipairs { left_win, right_win } do
    vim.api.nvim_win_call(win, function() vim.cmd "diffthis" end)
  end
  vim.t.compare = true
  vim.api.nvim_set_current_win(left_win)
end

function M.run(target)
  if vim.t.compare then
    vim.t.compare = nil
    if #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd.tabclose()
    else
      vim.cmd "diffoff!"
    end
    return
  end

  local left = vim.api.nvim_get_current_buf()
  if vim.bo[left].buftype ~= "" then
    vim.notify("비교할 문서 창에서 실행하세요", vim.log.levels.WARN)
    return
  end

  if target == CLIPBOARD then return open(left, clipboard_buf(vim.bo[left].filetype)) end
  if target and target ~= "" then
    if vim.fn.filereadable(vim.fn.expand(target)) == 0 then
      vim.notify("파일을 찾을 수 없습니다: " .. target, vim.log.levels.ERROR)
      return
    end
    return open(left, file_buf(vim.fn.expand(target)))
  end

  local choices = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= left and is_document(buf) then table.insert(choices, buf) end
  end
  table.insert(choices, CLIPBOARD)

  vim.ui.select(choices, {
    prompt = ("%s 와(과) 비교"):format(label(left)),
    format_item = function(item) return item == CLIPBOARD and "[클립보드]" or label(item) end,
  }, function(choice)
    if not choice then return end
    if choice == CLIPBOARD then
      open(left, clipboard_buf(vim.bo[left].filetype))
    else
      vim.fn.bufload(choice)
      open(left, choice)
    end
  end)
end

function M.complete(arg)
  return vim.list_extend(
    vim.startswith(CLIPBOARD, arg) and { CLIPBOARD } or {},
    vim.fn.getcompletion(arg, "file")
  )
end

return M
