-- loaded automatically by lazyvim. additions only.
local aug = vim.api.nvim_create_augroup
local au = vim.api.nvim_create_autocmd

-- highlight on yank
au("TextYankPost", {
  group = aug("highlight_yank", { clear = true }),
  callback = function()
    vim.highlight.on_yank({ timeout = 150 })
  end,
})

-- trim trailing whitespace on save (skip markdown — significant)
au("BufWritePre", {
  group = aug("trim_whitespace", { clear = true }),
  pattern = "*",
  callback = function()
    if vim.bo.filetype == "markdown" then
      return
    end
    local save = vim.fn.winsaveview()
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.winrestview(save)
  end,
})

-- gradle kotlin dsl files
au({ "BufRead", "BufNewFile" }, {
  group = aug("gradle_ft", { clear = true }),
  pattern = { "*.gradle.kts" },
  callback = function()
    vim.bo.filetype = "kotlin"
  end,
})
