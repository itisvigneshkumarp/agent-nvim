local M = {}
local sessions = {}

function M.root()
  local saved = vim.b.agent_nvim_root
  if saved then return saved end
  local file = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.getcwd()
  if vim.bo.buftype == "" and file ~= "" then
    local candidate = vim.fs.dirname(file)
    if candidate and vim.fn.isdirectory(candidate) == 1 then dir = candidate end
  end
  local result = vim.system({ "git", "-C", dir, "rev-parse", "--show-toplevel" }, { text = true }):wait()
  if result.code == 0 then return vim.trim(result.stdout) end
  return dir
end

local function open_session(argv)
  local root = M.root()
  if vim.fn.executable(argv[1]) ~= 1 then
    vim.notify("Command not found: " .. argv[1], vim.log.levels.WARN)
    return
  end
  local key = root .. "\n" .. table.concat(argv, "\n")
  local buf = sessions[key]
  if buf and vim.api.nvim_buf_is_valid(buf) then
    local win = vim.fn.bufwinid(buf)
    if win ~= -1 then
      if vim.api.nvim_get_current_win() == win and #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.api.nvim_win_hide(win)
      else
        vim.api.nvim_set_current_win(win)
        vim.cmd.startinsert()
      end
      return
    end
    vim.cmd("botright vsplit")
    vim.api.nvim_win_set_buf(0, buf)
    vim.cmd.startinsert()
    return
  end

  -- Do not automatically save modified files or send editor text to a model.
  local previous = vim.api.nvim_get_current_win()
  vim.cmd("botright vnew")
  buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false
  vim.b[buf].agent_nvim_root = root
  local ok, id = pcall(vim.fn.jobstart, argv, {
    term = true,
    cwd = root,
    on_exit = function()
      vim.schedule(function()
        if sessions[key] == buf then sessions[key] = nil end
      end)
    end,
  })
  if not ok or id <= 0 then
    vim.api.nvim_win_close(0, true)
    if vim.api.nvim_win_is_valid(previous) then vim.api.nvim_set_current_win(previous) end
    vim.notify("Could not launch " .. argv[1], vim.log.levels.ERROR)
    return
  end
  sessions[key] = buf
  vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>ac", function()
  open_session({ "codex" })
end, { desc = "Open/toggle Codex at project root" })
vim.keymap.set("n", "<leader>at", function()
  open_session({ vim.o.shell })
end, { desc = "Open/toggle project shell" })
vim.api.nvim_create_user_command("Agent", function(opts)
  open_session(opts.fargs)
end, { nargs = "+", desc = "Open another agent CLI, e.g. :Agent claude" })

return M
