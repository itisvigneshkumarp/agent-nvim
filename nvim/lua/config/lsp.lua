vim.diagnostic.config({ virtual_text = true, severity_sort = true, signs = true })
local map = vim.keymap.set
map("n", "<leader>d", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>dl", vim.diagnostic.setqflist, { desc = "Diagnostics to quickfix" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("AgentNvimLsp", { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then return end
    local function key(lhs, rhs, desc)
      map("n", lhs, rhs, { buffer = ev.buf, desc = desc })
    end
    key("gd", vim.lsp.buf.definition, "Go to definition")
    key("gr", vim.lsp.buf.references, "References")
    key("gI", vim.lsp.buf.implementation, "Implementation")
    key("K", vim.lsp.buf.hover, "Hover")
    key("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    key("<leader>ca", vim.lsp.buf.code_action, "Code action")
    key("<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "LSP format")
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      map("i", "<C-Space>", vim.lsp.completion.get, { buffer = ev.buf, desc = "LSP completion" })
    end
  end,
})

-- Only enable language servers already installed on PATH. No automatic downloads.
local servers = {
  lua_ls = "lua-language-server",
  pyright = "pyright-langserver",
  ts_ls = "typescript-language-server",
  gopls = "gopls",
  rust_analyzer = "rust-analyzer",
}
vim.lsp.config("lua_ls", {
  settings = { Lua = { diagnostics = { globals = { "vim" } }, telemetry = { enable = false } } },
})
for name, executable in pairs(servers) do
  if vim.fn.executable(executable) == 1 then vim.lsp.enable(name) end
end
