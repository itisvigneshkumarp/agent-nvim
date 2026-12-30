if vim.fn.has("nvim-0.11.3") ~= 1 then
  vim.notify("agent-nvim requires Neovim 0.11.3 or newer", vim.log.levels.ERROR)
  return
end

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.g.have_nerd_font = false

vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

require("config.options")
require("config.agent")
require("config.plugins")
require("config.lsp")
