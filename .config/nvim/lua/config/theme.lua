-- Follows the theme applied with tinty, see ~/.config/themes
local M = {}

local file = vim.fn.expand("~/.local/state/themes/nvim.lua")

-- Themes with a plugin of their own. The others are generated from their colours
local colorschemes = {
  ["base16-my-dracula"] = "dracula",
  ["base16-my-everforest"] = "everforest",
  ["base16-my-onedark"] = "onedark",
  ["base16-my-tokyonight"] = "tokyonight-night",
}

function M.load()
  -- Missing until the first "tinty apply"
  local ok, theme = pcall(dofile, file)
  if not ok then
    vim.cmd.colorscheme("everforest")
    return
  end

  vim.o.background = theme.variant
  local colorscheme = colorschemes[theme.scheme]
  if colorscheme then
    vim.cmd.colorscheme(colorscheme)
  else
    vim.cmd.highlight("clear")
    require("mini.base16").setup({ palette = theme.palette })
    vim.g.colors_name = theme.scheme
    -- Lets the status line and other plugins update their colours
    vim.api.nvim_exec_autocmds("ColorScheme", { pattern = theme.scheme })
  end
end

-- Sent by ~/.config/themes/apply.sh
vim.api.nvim_create_autocmd("Signal", {
  group = vim.api.nvim_create_augroup("tinty_theme", { clear = true }),
  pattern = "SIGUSR1",
  nested = true,
  callback = function()
    vim.schedule(M.load)
  end,
})

return M
