-- loaded automatically by lazyvim. additions only.
local opt = vim.opt

opt.relativenumber = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.confirm = true
opt.splitkeep = "screen"
opt.timeoutlen = 300
opt.updatetime = 200

-- spaces, not tabs, 2-wide for ts/js/json/yaml/lua
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2

-- search
opt.ignorecase = true
opt.smartcase = true

-- ui
opt.cursorline = true
opt.signcolumn = "yes"
opt.wrap = false
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- undo across sessions
opt.undofile = true
opt.undolevels = 10000

-- system clipboard
opt.clipboard = "unnamedplus"
