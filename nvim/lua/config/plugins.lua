local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(path) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", path,
  })
  if vim.v.shell_error ~= 0 then error("lazy.nvim bootstrap failed:\n" .. out) end
end
vim.opt.rtp:prepend(path)

require("lazy").setup({
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewFileHistory",
    },
    keys = {
      {
        "<leader>gv",
        "<cmd>DiffviewOpen HEAD<cr>",
        desc = "Review Git changes",
      },
      {
        "<leader>gx",
        "<cmd>DiffviewClose<cr>",
        desc = "Close Git review",
      },
      {
        "<leader>gl",
        "<cmd>DiffviewFileHistory %<cr>",
        desc = "File history",
      },
    },
  },
  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = {
      default_file_explorer = true,
      columns = {},
      view_options = {
        show_hidden = true,
      },
    },
    keys = {
      { "-", "<cmd>Oil<cr>", desc = "Parent directory" },
      { "<leader>e", "<cmd>Oil<cr>", desc = "Explorer" },
    },
  },
  {
    "ibhagwan/fzf-lua",
    opts = { files = { file_icons = false, git_icons = false },
      grep = { file_icons = false, git_icons = false },
      git = { status = { file_icons = false } } },
    keys = {
      { "<leader>ff", function() require("fzf-lua").files({ cwd = require("config.agent").root() }) end, desc = "Find project files" },
      { "<leader>fg", function() require("fzf-lua").live_grep({ cwd = require("config.agent").root() }) end, desc = "Search project" },
      { "<leader>fb", function() require("fzf-lua").buffers() end, desc = "Buffers" },
      { "<leader>gs", function() require("fzf-lua").git_status({ cwd = require("config.agent").root() }) end, desc = "Git status" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function key(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
        end
        key("]c", function() if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end end, "Next Git hunk")
        key("[c", function() if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end end, "Previous Git hunk")
        key("<leader>gp", gs.preview_hunk, "Preview Git hunk")
        key("<leader>gh", gs.stage_hunk, "Stage/unstage Git hunk")
        key("<leader>gb", gs.blame_line, "Git blame line")
        key("<leader>gd", gs.diffthis, "Git diff buffer")
      end,
    },
  },
  { "neovim/nvim-lspconfig", lazy = false },
}, {
  defaults = { lazy = false },
  rocks = { enabled = false },
  lockfile = vim.fn.stdpath("config") .. "/lazy-lock.json",
  checker = { enabled = false },
  change_detection = { notify = false },
  local_spec = false, -- Do not execute repository-local lazy plugin specs.
  install = { colorscheme = { "habamax" } },
})
