return {
  {
    "m4xshen/hardtime.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim" },
    opts = {
      max_count = 4,
      disable_mouse = false,
      restriction_mode = "hint",
      disabled_filetypes = { "qf", "netrw", "lazy", "mason", "help", "neo-tree", "aerial" },
    },
  },
}
