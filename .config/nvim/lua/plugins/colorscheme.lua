-- Which one is used depends on the theme, see lua/config/theme.lua
return {
  { "neanias/everforest-nvim" },
  { "rebelot/kanagawa.nvim" },
  { "Mofiqul/dracula.nvim", lazy = true },
  { "navarasu/onedark.nvim", lazy = true },
  { "nvim-mini/mini.base16", lazy = true },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        require("config.theme").load()
      end,
    },
  },
}
