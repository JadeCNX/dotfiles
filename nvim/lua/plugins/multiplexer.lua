-- Move between nvim splits; at the edge hand off to tmux or herdr panes.
local function navigate(tmux_cmd, wincmd, herdr_dir)
  return function()
    if vim.env.TMUX or not vim.env.HERDR_PANE_ID then
      return vim.cmd(tmux_cmd)
    end
    local win = vim.api.nvim_get_current_win()
    vim.cmd.wincmd(wincmd)
    if vim.api.nvim_get_current_win() == win then
      vim.system({ "herdr", "pane", "focus", "--pane", vim.env.HERDR_PANE_ID, "--direction", herdr_dir })
    end
  end
end

return {
  {
    "christoomey/vim-tmux-navigator",
    keys = function()
      return {
        { "<C-H>", navigate("TmuxNavigateLeft", "h", "left"), mode = { "n", "v", "t" }, desc = "Navigate Left" },
        { "<C-L>", navigate("TmuxNavigateRight", "l", "right"), mode = { "n", "v", "t" }, desc = "Navigate Right" },
        { "<C-J>", navigate("TmuxNavigateDown", "j", "down"), mode = { "n", "v", "t" }, desc = "Navigate Down" },
        { "<C-K>", navigate("TmuxNavigateUp", "k", "up"), mode = { "n", "v", "t" }, desc = "Navigate Up" },
      }
    end,
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
      vim.g.tmux_navigator_disable_when_zoomed = 1
      vim.g.tmux_navigator_preserve_zoom = 1
    end,
  },
}
