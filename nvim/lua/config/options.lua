local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.splitright = true
o.splitbelow = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.ignorecase = true
o.smartcase = true
o.undofile = true
o.hidden = true
o.autoread = true
o.updatetime = 250
o.scrolloff = 5
o.completeopt = { "menu", "menuone", "noselect" }
o.grepprg = "rg --vimgrep --smart-case"
o.grepformat = "%f:%l:%c:%m"
o.statusline = "%f %m%r%h%w %= %y %l:%c %p%%"
vim.cmd.colorscheme("habamax")

local map = vim.keymap.set
map("n", "<Esc>", "<cmd>nohlsearch<cr>")
map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save file" })
map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Browse directory" })
map("n", "<leader>q", "<cmd>copen<cr>", { desc = "Quickfix" })
map("n", "<leader>r", "<cmd>checktime<cr>", { desc = "Check external edits" })
map({ "n", "x" }, "<leader>y", '"+y', { desc = "Copy to system clipboard" })
map("n", "<leader>p", '"+p', { desc = "Paste from system clipboard" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal normal mode" })
map("n", "<leader>k", "<cmd>close<cr>", { desc = "Close split" })

-- A CLI agent may edit files while Neovim is open.
-- checktime detects conflicts rather than silently replacing unsaved edits.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "TermLeave" }, {
  group = vim.api.nvim_create_augroup("AgentNvimReload", { clear = true }),
  callback = function()
    if vim.fn.getcmdwintype() == "" then vim.cmd("checktime") end
  end,
})
