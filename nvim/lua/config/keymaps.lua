-- loaded automatically by lazyvim. leader is space.
local map = vim.keymap.set

-- save / quit
map("n", "<leader>w", "<cmd>w<cr>", { desc = "save" })
map("n", "<leader>q", "<cmd>confirm qa<cr>", { desc = "quit all" })

-- buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "prev buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "next buffer" })
map("n", "<leader>bd", "<cmd>bd<cr>", { desc = "delete buffer" })

-- better up/down on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- keep cursor centred
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "n", "nzzzv")
map("n", "N", "Nzzzv")

-- move selection
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "move selection up" })

-- paste without yanking replaced text
map("x", "p", [["_dP]])

-- clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>")

-- symbol outline (aerial — installed via lazy extra)
map("n", "<leader>cs", "<cmd>AerialToggle!<cr>", { desc = "symbols outline" })
