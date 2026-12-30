# Agent Neovim

A small, terminal-first Neovim setup for macOS and Linux. Neovim is the editor;
the coding agent is a separate CLI. No editor distribution, Node plugin
host, AI editor plugin, file-tree plugin, or automatic tool installer.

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

## Four plugins, including the manager

| Component | Purpose |
|---|---|
| lazy.nvim | Plugin install and lockfile |
| fzf-lua | Files, grep, buffers, changed files |
| gitsigns.nvim | Changed-line signs, hunk inspection and staging |
| nvim-lspconfig | Native LSP server configurations |

Everything else uses Neovim: netrw, terminal, quickfix, diagnostics,
completion, undo, statusline and colorscheme.

No Nerd Font is needed. Native completion triggers on server-defined
characters; use Ctrl-Space for manual completion and Ctrl-Y to accept. If
your terminal intercepts Ctrl-Space, use Ctrl-X Ctrl-O for omnifunc after
an LSP attaches. Ctrl-N / Ctrl-P navigate the menu.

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
C/C++ are not enabled by default. Use `:checkhealth vim.lsp` in a source file.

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

Review:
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
| Space e | Built-in file browser |
| Space gs | Git status picker |
| ]c / [c | Next / previous changed hunk |
| Space gp / gh / gb / gd | Preview hunk / stage-unstage hunk / blame line / buffer diff |
| gd / gr / gI / K | Definition / references / implementation / hover |
| Space rn / ca / lf | Rename / code action / format |
| Space d / dl | Current diagnostic / diagnostics quickfix list |
| Space ac / at | Codex / project shell |
| Esc Esc (terminal mode) | Leave terminal insert mode |
| Ctrl-w h/j/k/l | Focus splits |
| Space w / k / r | Save / close split / check external edits |
| Space q | Open quickfix |
| Space y / p | Explicit system clipboard copy / paste |

For system clipboard on Linux, install xclip (X11) or wl-clipboard
(Wayland) as appropriate. macOS usually has pbcopy/pbpaste.

## Source control and portable configuration

```sh
cd ~/dotfiles/agent-nvim
git init -b main
git add .
git commit -m "Minimal agentic Neovim setup"
# Create a private remote and substitute your URL:
git remote add origin <your-private-repo-url>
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
The starter was syntax-checked and installer tests passed; an interactive
Neovim session, real plugin bootstrap and agent login were not tested in
the creation environment, which lacked Neovim and GitHub access.

References:
- https://neovim.io/doc/user/lsp/
- https://github.com/neovim/nvim-lspconfig
- https://lazy.folke.io/usage/lockfile
- https://github.com/ibhagwan/fzf-lua
- https://github.com/lewis6991/gitsigns.nvim
- https://learn.chatgpt.com/docs/codex/cli
