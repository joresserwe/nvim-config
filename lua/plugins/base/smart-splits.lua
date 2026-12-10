-- Load early when a mux is detected (uses core.platform).
local platform = require "core.platform"
local kitty = platform.in_kitty and not platform.in_tmux
local mux = platform.in_tmux or platform.in_kitty

return {
  "smart-splits-nvim/smart-splits.nvim",
  tag = "v2.1.1-final",
  lazy = not kitty,
  event = not kitty and mux and "VeryLazy" or nil,
  opts = { ignored_filetypes = { "nofile", "quickfix", "qf", "prompt" }, ignored_buftypes = { "nofile" } },
  keys = {
    { "<C-H>", function() require("smart-splits").move_cursor_left() end, desc = "Move to left split" },
    { "<C-J>", function() require("smart-splits").move_cursor_down() end, desc = "Move to below split" },
    { "<C-K>", function() require("smart-splits").move_cursor_up() end, desc = "Move to above split" },
    { "<C-L>", function() require("smart-splits").move_cursor_right() end, desc = "Move to right split" },
    { "<C-Up>", function() require("smart-splits").resize_up() end, desc = "Resize split up" },
    { "<C-Down>", function() require("smart-splits").resize_down() end, desc = "Resize split down" },
    { "<C-Left>", function() require("smart-splits").resize_left() end, desc = "Resize split left" },
    { "<C-Right>", function() require("smart-splits").resize_right() end, desc = "Resize split right" },
  },
}
