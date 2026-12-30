# Agent Neovim

A small, terminal-first Neovim setup for macOS and Linux. Neovim is the editor;
the coding agent is a separate CLI. No editor distribution, Node plugin
host, AI editor plugin, persistent file-tree sidebar, or automatic tool installer.

## Install

Requires Neovim **0.11.3+**, Git, ripgrep and a recent fzf (prefer >= 0.60),
plus Bash. An internet connection to GitHub is required on first launch.

macOS (Homebrew):
```sh
brew install neovim git ripgrep fzf
```

Ubuntu/Debian:
```sh
sudo apt update
sudo apt install git ripgrep fzf
```

Install Neovim from https://github.com/neovim/neovim/releases if your distro
offers an older version. Use the appropriate Linux architecture and official
release instructions. Upgrade fzf from https://github.com/junegunn/fzf/releases
if your package manager provides an older version. Fedora / Arch users can
use their usual package manager and verify versions.

```sh
nvim --version
fzf --version
git --version
rg --version
```

Extract the archive into a permanent directory (for example
`~/dotfiles/agent-nvim`), then:

```sh
cd ~/dotfiles/agent-nvim
./install.sh
NVIM_APPNAME=agent-nvim nvim
```

The installer creates a symlink at
`${XDG_CONFIG_HOME:-$HOME/.config}/agent-nvim` and synchronizes plugins.
It refuses to overwrite an existing directory or unrelated symlink. Your
normal `~/.config/nvim` and its data are untouched.

Add this alias to `~/.zshrc` or `~/.bashrc`:
```sh
alias anvim='NVIM_APPNAME=agent-nvim nvim'
export EDITOR='nvim'
```
Use `anvim .` to open a project. For Git to use this profile rather than
your ordinary Neovim: `git config --global core.editor 'env NVIM_APPNAME=agent-nvim nvim'`.
That is optional and changes your global Git config.

## Six plugins, including the manager

| Component | Purpose |
|---|---|
| lazy.nvim | Plugin install and lockfile |
| fzf-lua | Files, grep, buffers, changed files |
| gitsigns.nvim | Changed-line signs, hunk inspection and staging |
| nvim-lspconfig | Native LSP server configurations |
| oil.nvim | Editable directory browser and file management |
| diffview.nvim | Multi-file Git diff review and file history |

Everything else uses Neovim: terminal, quickfix, diagnostics,
completion, undo, statusline and colorscheme.

No Nerd Font is needed. Native completion triggers on server-defined
characters; use Ctrl-Space for manual completion and Ctrl-Y to accept. If
your terminal intercepts Ctrl-Space, use Ctrl-X Ctrl-O for omnifunc after
an LSP attaches. Ctrl-N / Ctrl-P navigate the menu.

## Upgrade the original four-plugin starter

If you already added Oil and Diffview, skip this section. A fresh clone of
your updated, committed dotfiles should already contain these entries.

Add the following two specifications **inside the first table** of
`require("lazy").setup({ ... }, { ... })` in
`nvim/lua/config/plugins.lua`:

```lua
{
  "stevearc/oil.nvim",
  lazy = false,
  opts = {
    default_file_explorer = true,
    columns = {},
    view_options = { show_hidden = true },
    skip_confirm_for_simple_edits = false,
  },
  keys = {
    { "-", "<cmd>Oil<cr>", desc = "Parent directory" },
    { "<leader>e", "<cmd>Oil<cr>", desc = "Explorer" },
  },
},
{
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
  keys = {
    { "<leader>gv", "<cmd>DiffviewOpen HEAD<cr>", desc = "Review Git changes" },
    { "<leader>gx", "<cmd>DiffviewClose<cr>", desc = "Close Git review" },
    { "<leader>gl", "<cmd>DiffviewFileHistory %<cr>", desc = "File history" },
  },
},
```

Remove the old `<leader>e` mapping to `Explore` from
`nvim/lua/config/options.lua`. Restart Neovim and run `:Lazy install`.
Review the generated lockfile diff before committing.

## File navigation and management

Use fzf-lua to locate known files and symbols by name or text, and Oil
to explore directories or manage files without keeping a sidebar open.

- `Space ff`: find project files; `Space fg`: live text search;
  `Space fb`: switch buffers. Press Esc to dismiss the picker.
- `Space e` or `-`: open Oil; Enter opens the selected file or directory;
  `-` inside Oil goes up one directory.
- Oil treats its directory listing as an editable buffer. Add a line for
  a new file (or a name ending with / for a directory), edit a name to
  rename, or delete a line to remove a file. Use `:w` and review the
  proposed filesystem operations before confirming. Git-tracked files
  remain subject to ordinary Git review; untracked deletions may not be
  recoverable. No additional icon provider is needed.

## Review agent changes with Diffview

From an existing Git repository with at least one commit:

- `Space gv` / `:DiffviewOpen HEAD`: compare working tree changes with
  HEAD, including staged and unstaged tracked changes. Check untracked
  files with Git status as well.
- Tab / Shift-Tab: navigate changed files in the Diffview.
- `Space gl` / `:DiffviewFileHistory %`: review the current file's history.
- `Space gx` / `:DiffviewClose`: close the review.
- `Space gs`: changed files via fzf-lua; `Space gp`: preview the current
  hunk; `Space gh`: stage or unstage the current hunk.
- Run tests and inspect `git diff --cached` before committing.

## Language tools

Only install the language servers you use; the configuration detects
executables on PATH at startup. LSPs are not installed by this installer.

| Language | Install separately |
|---|---|
| Lua | `brew install lua-language-server` on macOS; official LuaLS release on Linux |
| TypeScript/JS | `npm install -g typescript typescript-language-server` |
| Python | `npm install -g pyright` |
| Go | `go install golang.org/x/tools/gopls@latest` (ensure Go bin is on PATH) |
| Rust | `rustup component add rust-analyzer` |

Install Node, Go or Rust using your normal version manager only if needed.
For a team, prefer project- or toolchain-pinned versions where possible.
Add further servers in `nvim/lua/config/lsp.lua`; Java, Kotlin, C# and
C/C++ are not enabled by default. Use `:checkhealth vim.lsp` after opening a source file, or
`:lua =vim.lsp.get_clients({bufnr = 0})` in that file. No active clients
is normal when no matching source buffer is open.

For Go, install Go and gopls and initialize a module in a new test
directory. Verify navigation with gd, gr and K, rename a symbol with
Space rn, and deliberately misformat code before trying Space lf.
The optional gotmpl filetype warning is not a blocker for ordinary Go
files. If you do not edit Go templates, you may override the gopls
filetypes before the server-enable loop in lsp.lua:
```lua
vim.lsp.config("gopls", { filetypes = { "go", "gomod", "gowork" } })
```
Otherwise leave its default filetypes in place.

Formatting uses available LSP formatters (manual <Space>lf). Project-specific
formatter, lint and test commands stay in the repository; use the project
shell for them. There is no format-on-save, no debugger, no external
Treesitter plugin, and no inline AI autocomplete in this starter.

## Agent setup

Install your agent separately. For Codex, with Node/npm available:

```sh
npm install -g @openai/codex
codex
```

Follow the sign-in prompts. Do not put tokens or API keys in these dotfiles.
Check your installed version's current sandbox/approval controls; prefer
workspace-scoped write access and explicit approvals for external/network
operations. The Neovim integration does not change the agent's permissions
or grant blanket approval.

Open your repository:

```sh
cd ~/projects/my-service
anvim .
```

- Press Space ac for Codex in a right-hand terminal, rooted in the Git
  worktree containing the current file.
- Press Space at for a shell in that worktree.
- On demand, `:Agent claude` or `:Agent aider` launches an installed
  alternative. The command takes executable and whitespace-separated
  arguments, not shell scripts or pipelines.
- Escape twice to leave terminal mode. Then use Ctrl-w h/l to move between
  splits, or Space k to close/hide the split. Reopening while a process is
  running reuses that session. Leaving the split does not quit the CLI.
- Save your files before asking the agent to edit them. Focus changes and
  Space r trigger external file checks. If a modified editor buffer
  conflicts with agent edits, review the conflict before saving.
- The agent reads saved files from disk. Unsaved text is not automatically
  sent. Tell it the file path, line range, and expected behavior.
- Running more than one agent in a single working tree is discouraged.

Copy `templates/AGENTS.md` into a project if it lacks agent instructions,
and fill in the real test/build commands. Commit it with the project.
Respect any project instructions already present.

## Worktree-first workflow

From a clean project working tree:
```sh
git status --short
git fetch origin
git worktree add -b agent/fix-login ../my-service-fix origin/main
cd ../my-service-fix
anvim .
```
Replace origin/main with your actual reviewed base branch. A worktree has
its own files and index, but shares the repository and Git history. It is
not a security sandbox. Install project dependencies in the new worktree
as required.

Suggested first prompt:
> Read AGENTS.md and the relevant code. Explain your plan and assumptions
> before edits. Fix the login issue with the smallest change; add a
> regression test; run the relevant checks. Do not commit or push.

Review first in Diffview (Space gv), then close it (Space gx).

Review and verify in the shell:
```sh
git status --short
git diff --stat
git diff
git diff --check
git diff --cached
# Run the actual repository tests, lint and build.
git add -p
# Review new/untracked files separately before staging them.
git diff --cached
git commit -m "Fix login regression"
```

Push/open a pull request only when ready. After the work is merged, from
the original checkout use `git worktree remove ../my-service-fix` if it is
clean, and remove the local branch if no longer needed.

## Keybindings

Leader = Space. Keys are pressed in sequence.

| Keys | Action |
|---|---|
| Space ff / fg / fb | Project files / live grep / open buffers |
| Space e / - | Oil explorer / parent directory |
| Space gs | Git status picker |
| Space gv / gx / gl | Diffview review / close / current file history |
| Tab / Shift-Tab (Diffview) | Next / previous changed file |
| ]c / [c | Next / previous changed hunk |
| Space gp / gh / gb / gd | Preview hunk / stage-unstage hunk / blame line / buffer diff |
| gd / gr / gI / K | Definition / references / implementation / hover |
| Space rn / ca / lf | Rename / code action / format |
| Space d / dl | Current diagnostic / diagnostics quickfix list |
| Space ac / at | Codex / project shell |
| Esc Esc (terminal mode) | Leave terminal insert mode |
| Ctrl-w h/j/k/l | Focus splits |
| Space w / k / r | Save / close split / check external edits |
| Space q / :cclose | Open / close quickfix |
| :cnext / :cprev | Next / previous quickfix result |
| Ctrl-o / Ctrl-i | Jump backward / forward |
| j or k after K | Move cursor to dismiss unfocused hover |
| K again, then :close | Focus and close hover window |
| Space y / p | Explicit system clipboard copy / paste |

Optional: if you added the quickfix shortcuts from the setup walkthrough,
Space qc closes quickfix and Space qo opens it. These are not required.
To avoid a prefix conflict with the original Space q mapping, replace
that mapping rather than keeping all three.

For system clipboard on Linux, install xclip (X11) or wl-clipboard
(Wayland) as appropriate. macOS usually has pbcopy/pbpaste.

## Source control and portable configuration

```sh
cd ~/dotfiles/agent-nvim
git init -b main
git add .
git commit -m "Minimal agentic Neovim setup"
# Create a private remote and substitute your URL:
git remote add origin 'git@github.com:YOUR_USERNAME/agent-nvim.git'
git push -u origin main
```

The first successful plugin installation generates
`nvim/lazy-lock.json`. Commit that file: it pins plugin revisions. This
starter intentionally does not ship a made-up lockfile. On another
macOS/Linux machine, install the prerequisites, clone the repository to a
permanent path, and run `./install.sh`; it uses Lazy restore with an
existing lockfile.

Update deliberately on one machine: `:Lazy update`, verify editing,
search, Git, and LSP, inspect the lockfile diff, then commit it. Pull the
change on other systems and run `:Lazy restore`. If you need a rollback,
restore the last working lockfile from Git and use `:Lazy restore` again.

The lockfile pins plugins, not Neovim, fzf, language servers, or agent
binaries. Pin those separately when strict environment reproducibility is
needed. Machine-local credentials and runtime caches never belong in Git.

## Health-check cleanup

Do not install dependencies just to make all optional health checks green.

### Disable unused remote plugin providers

Set these in `nvim/init.lua`, before any require calls, if no plugin
needs the corresponding remote provider:

```lua
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
```

This does not disable Node, Python, Go, or other language development,
external LSPs, or agent CLIs.

### Disable unused LuaRocks support

In the **second table** of `require("lazy").setup({ ... }, { ... })`
in `nvim/lua/config/plugins.lua`, add:

```lua
rocks = { enabled = false },
```

None of the six plugins listed here requires LuaRocks. Restart Neovim
and verify the effective settings:

```vim
:echo $MYVIMRC
:echo $NVIM_APPNAME
:lua print(vim.g.loaded_python3_provider)
:lua print(require("lazy.core.config").options.rocks.enabled)
:checkhealth lazy
:checkhealth vim.provider
```

The app name should be agent-nvim, the Python provider setting should
be 0, and rocks.enabled should be false. MYVIMRC may point to the
actual dotfiles directory rather than the symlink; both are expected.

### Open file limit and terminal

If health reports a low file descriptor limit, check `ulimit -Sn`
and `ulimit -Hn` in the shell. If the soft limit is below 8192 and the
hard limit permits it, add `ulimit -Sn 8192` to your shell rc file and
restart the terminal. Do not change system-wide limits just for Neovim.

Apple Terminal's unsupported graphics protocol warning is not a blocker
for text-based editing, Oil, Diffview or Codex. A modern terminal such
as Ghostty is optional.

## Troubleshooting and uninstall

- `:checkhealth`, `:Lazy`, `:checkhealth vim.lsp` and `:messages`.
- Ensure nvim, fzf, rg, git, agent and language servers are on PATH.
- Run `:Lazy restore` after cloning a committed lockfile.
- To unlink the isolated profile, first check `ls -ld ~/.config/agent-nvim`
  (or the equivalent XDG path). If it points at this repo, run
  `unlink "${XDG_CONFIG_HOME:-$HOME/.config}/agent-nvim"`.
  The Git project and cached plugins remain. The ordinary nvim profile is
  unaffected.

## Validation

Run `bash tests/install-test.sh` to test symlink idempotence and collision
protection; `--link-only` skips network and dependencies for this test.
The original starter was syntax-checked and its installer tests passed.
The walkthrough has since verified Go code navigation, renaming and
formatting on the user’s Mac. This README documents the six-plugin setup
from that walkthrough; the other local configuration files and plugin
lockfile were not inspected as part of this documentation update.
Run :Lazy, check the six plugins, and verify the mappings and Codex session
on each new machine.

References:
- https://neovim.io/doc/user/lsp/
- https://github.com/neovim/nvim-lspconfig
- https://lazy.folke.io/usage/lockfile
- https://github.com/ibhagwan/fzf-lua
- https://github.com/lewis6991/gitsigns.nvim
- https://github.com/stevearc/oil.nvim
- https://github.com/sindrets/diffview.nvim
- https://lazy.folke.io/configuration
- https://neovim.io/doc/user/provider.html
- https://learn.chatgpt.com/docs/codex/cli
