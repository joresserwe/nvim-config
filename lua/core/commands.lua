local platform = require "core.platform"

return {
  Compare = {
    function(opts) require("core.compare").run(opts.args) end,
    nargs = "?",
    complete = function(arg) return require("core.compare").complete(arg) end,
    desc = "현재 문서를 다른 문서·파일·클립보드와 비교",
  },
  CopyPath = {
    function()
      local copy = require "core.copy"
      local path = vim.api.nvim_buf_get_name(0)
      local items = {}

      if path ~= "" and vim.bo.buftype == "" then
        items = {
          { label = "상대 경로", preview = vim.fn.fnamemodify(path, ":."), run = copy.relative_path },
          { label = "절대 경로", preview = path, run = copy.absolute_path },
          { label = "파일명", preview = vim.fn.fnamemodify(path, ":t"), run = copy.filename },
        }
        if platform.is_wsl or platform.is_windows then
          table.insert(items, { label = "Windows 절대 경로", run = copy.windows_path })
        end
      end
      table.insert(items, { label = "전체 내용", run = copy.contents })

      vim.ui.select(items, {
        prompt = "Copy",
        format_item = function(item) return item.preview and (item.label .. ": " .. item.preview) or item.label end,
      }, function(choice)
        if choice then choice.run() end
      end)
    end,
    desc = "파일 경로/내용 복사 (상대/절대/파일명/Windows/전체 내용)",
  },
}
