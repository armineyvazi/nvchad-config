# Customization Guide

This guide explains how this NvChad config is organized and how to extend it safely. NvChad is loaded as a **plugin** — you never edit NvChad source directly; you override through the files in this repo.

## How NvChad Config Works

```
init.lua
  └── lazy.nvim bootstraps plugins
        ├── NvChad/NvChad (v2.5)     ← core framework, UI, defaults
        └── lua/plugins/init.lua     ← your extra plugins
  └── require "options"              ← your options on top of nvchad.options
  └── require "autocmds"             ← your autocmds on top of nvchad.autocmds
  └── require "mappings"             ← your keymaps on top of nvchad.mappings
```

**Rule of thumb:** if NvChad already provides something (statusline, tabline, LSP defaults, telescope mappings), extend it — don't rewrite it.

---

## File Reference

### `init.lua`

Entry point. Only edit this if you need to:

- Change the NvChad branch (`v2.5` is pinned for stability)
- Add another plugin import path
- Change load order

```lua
-- Pin a different NvChad version (not recommended unless you know why)
branch = "v2.5",
```

### `lua/chadrc.lua`

Central config for NvChad UI and Mason. Structure must match [nvconfig.lua](https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua).

#### Themes

Browse themes in Neovim:

```vim
:TcTheme          " pick a theme interactively
:lua print(require("base46").get_theme_tb("chadracula"))  " inspect a theme
```

Change default theme:

```lua
M.base46 = {
  theme = "dark_horizon",   -- try: chadracula, nord, catppuccin, etc.
}
```

Override highlight groups:

```lua
M.base46 = {
  theme = "dark_horizon",
  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
    LineNr = { fg = "#737994" },
  },
}
```

#### Mason (auto-install LSP tools)

Packages listed here install automatically when Mason loads:

```lua
M.mason = {
  pkgs = {
    "gopls",
    "clangd",
    "clang-format",
    "rust-analyzer",
    "codelldb",    -- C/C++/Rust debugger
    "delve",       -- Go debugger
    -- add more: "pyright", "typescript-language-server", "eslint_d", etc.
  },
}
```

After adding a package, restart Neovim or run `:MasonToolsInstall`.

#### UI toggles

```lua
M.nvdash = { load_on_startup = true }   -- dashboard on startup

M.ui = {
  tabufline = { lazyload = false },     -- always show buffer tabs
  statusline = { theme = "default" },
}
```

### `lua/options.lua`

Neovim options. Always require NvChad defaults first:

```lua
require "nvchad.options"

local o = vim.o
o.relativenumber = true
o.scrolloff = 8
o.swapfile = false
o.clipboard = "unnamedplus"   -- sync with system clipboard (macOS)
```

Common options:

| Option | Effect |
|--------|--------|
| `o.number = true` | Absolute line numbers |
| `o.relativenumber = true` | Relative line numbers |
| `o.wrap = true` | Soft wrap long lines |
| `o.tabstop = 4` | Tab width |
| `o.expandtab = true` | Spaces instead of tabs |
| `o.signcolumn = "yes"` | Always show sign column (for diagnostics) |

### `lua/mappings.lua`

Keymaps. NvChad defaults are loaded first; your maps override or add:

```lua
require "nvchad.mappings"

local map = vim.keymap.set

-- Normal mode
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })
map("n", "<leader>q", "<cmd>q<cr>", { desc = "Quit" })

-- Insert mode
map("i", "jk", "<ESC>")

-- Visual mode
map("v", "<", "<gv")   -- indent without losing selection
map("v", ">", ">gv")

-- With Lua functions
map("n", "<leader>xx", function()
  require("telescope.builtin").diagnostics()
end, { desc = "Diagnostics" })
```

**Leader key** is `<Space>` (set in `init.lua`).

Use `{ desc = "..." }` so mappings appear in which-key (`<Space>` then wait).

### `lua/autocmds.lua`

Autocmds run on events (file open, save, etc.). Current templates trigger on `BufNewFile`:

| Pattern | Template |
|---------|----------|
| `*.go` | `package main` or `package <dirname>` |
| `*.c` | stdio hello-world skeleton |
| `*.cpp` | iostream skeleton |
| `*.h` | include guard |
| `*.rs` | `fn main()` skeleton |

Add your own:

```lua
local autocmd = vim.api.nvim_create_autocmd

autocmd("BufWritePre", {
  pattern = "*.go",
  callback = function()
    -- run goimports before save (if not using conform)
  end,
})

autocmd("FileType", {
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})
```

### `lua/plugins/init.lua`

All custom plugins go here. Lazy.nvim handles installation.

#### Plugin template

```lua
{
  "author/plugin-name",
  event = "VeryLazy",       -- load after startup (fast boot)
  -- or: lazy = false,      -- load immediately
  dependencies = { "other/plugin" },
  opts = {
    -- plugin options passed to setup()
  },
  config = function()
    require("plugin-name").setup({ ... })
  end,
},
```

#### Override an NvChad-bundled plugin

Use the same plugin name with new `opts`:

```lua
{
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = { "python", "typescript", "json" },
    highlight = { enable = true },
  },
},
```

Lazy merges your `opts` with NvChad's defaults.

#### Current plugins explained

| Plugin | Purpose | Config file |
|--------|---------|-------------|
| `conform.nvim` | Format on save | `lua/configs/conform.lua` |
| `nvim-lspconfig` | LSP servers | `lua/configs/lspconfig.lua` |
| `nvim-dap` + `dap-ui` + `dap-go` | Debugging | `lua/configs/dap.lua` |
| `avante.nvim` | AI assistant | inline in `plugins/init.lua` |
| `nvim-treesitter` | Syntax highlighting | inline `opts` |

---

## Adding a New Language

Example: **Python**

### 1. Mason package (`lua/chadrc.lua`)

```lua
M.mason = {
  pkgs = {
    -- existing...
    "pyright",
    "ruff",       -- linter/formatter
  },
}
```

### 2. Treesitter (`lua/plugins/init.lua`)

```lua
{
  "nvim-treesitter/nvim-treesitter",
  opts = {
    ensure_installed = {
      -- existing...
      "python",
    },
  },
},
```

### 3. LSP (`lua/configs/lspconfig.lua`)

```lua
vim.lsp.config("pyright", {
  settings = {
    python = {
      analysis = { typeCheckingMode = "basic" },
    },
  },
})
vim.lsp.enable "pyright"
```

### 4. Formatter (`lua/configs/conform.lua`)

```lua
formatters_by_ft = {
  -- existing...
  python = { "ruff_format" },   -- or "black"
},
```

Restart Neovim, run `:MasonToolsInstall`, open a `.py` file — LSP should attach.

---

## LSP Deep Dive

This config uses Neovim 0.11+ native LSP API (`vim.lsp.config` / `vim.lsp.enable`), matching NvChad v2.5.

### Check LSP status

```vim
:LspInfo              " attached clients per buffer
:checkhealth vim.lsp  " health check
:Mason                " installed tools
```

### Per-project LSP settings

Create `.nvim.lua` or `nvim.lua` in your project root:

```lua
-- myproject/nvim.lua
return {
  lsp = {
    gopls = {
      settings = {
        gopls = { gofumpt = true },
      },
    },
  },
}
```

Or use `lua/ftplugin/go.lua` for filetype-specific config.

### Disable LSP for a filetype

```lua
vim.lsp.disable({ "html", "cssls" })
```

---

## Formatting (conform.nvim)

Config: `lua/configs/conform.lua`

```lua
local options = {
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports", "gofmt" },
    python = { "ruff_format" },
  },
  format_on_save = {
    timeout_ms = 500,
    lsp_fallback = true,   -- use LSP format if no formatter
  },
}
```

Manual format: `<Space>lf` (NvChad default) or:

```vim
:ConformInfo    " see which formatter ran
```

Disable format-on-save for one session:

```vim
:let g:format_on_save = false
```

---

## Debugging (DAP)

Config: `lua/configs/dap.lua`

### Go

1. Install delve: Mason → `delve`, or `go install github.com/go-delve/delve/cmd/dlv@latest`
2. Open a Go project with `go.mod`
3. Set breakpoints: `<Space>db`
4. Start: `<Space>dc`

### C/C++ (codelldb)

Add a `.vscode/launch.json` or configure in `dap.lua`:

```lua
dap.configurations.cpp = {
  {
    name = "Launch",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
  },
}
```

### Rust

Uses codelldb via Mason. Requires a debug build:

```bash
cargo build
```

---

## AI (Avante.nvim)

Configured in `lua/plugins/init.lua`.

### Change provider

```lua
opts = {
  provider = "openai",   -- or "claude", "azure", "copilot"
},
```

### Environment variables

| Provider | Variable |
|----------|----------|
| Claude | `ANTHROPIC_API_KEY` |
| OpenAI | `OPENAI_API_KEY` |
| Azure | `AZURE_OPENAI_API_KEY`, `AZURE_OPENAI_ENDPOINT` |

Add to `~/.zshrc`:

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
```

### Disable Avante

Comment out or remove the `avante.nvim` block in `lua/plugins/init.lua`, then `:Lazy sync`.

---

## Performance Tips

`lua/configs/lazy.lua` already disables unused built-in plugins. Additional tips:

```lua
-- lazy.lua
return {
  defaults = { lazy = true },   -- don't load plugins until needed
  performance = {
    rtp = {
      disabled_plugins = { ... },  -- already configured
    },
  },
}
```

Heavy plugins should use `event = "VeryLazy"` or `ft = "go"` to load only when needed.

Check startup time:

```vim
:Lazy profile
```

---

## Syncing Across Machines

```bash
# Machine A — push changes
cd ~/.config/nvim
git add -A && git commit -m "update config" && git push

# Machine B — pull
cd ~/.config/nvim
git pull
nvim
:Lazy sync
:MasonToolsInstall
```

Plugin binaries and Mason packages are **not** in git — each machine installs them locally via Mason.

---

## Useful NvChad Commands

| Command | Description |
|---------|-------------|
| `:NvCheatsheet` or `<Space>h` | All default keymaps |
| `:TcTheme` | Theme picker |
| `:Mason` | Package manager |
| `:Lazy` | Plugin manager UI |
| `:Lazy sync` | Update plugins |
| `:Lazy clean` | Remove unused plugins |
| `:checkhealth` | Neovim health checks |
| `:LspInfo` | LSP client status |
| `:ConformInfo` | Formatter info |
| `:messages` | Recent errors/warnings |

---

## Common Customization Recipes

### Enable dashboard on startup

```lua
-- chadrc.lua
M.nvdash = { load_on_startup = true }
```

### Transparent background

```lua
-- chadrc.lua
M.base46 = {
  theme = "dark_horizon",
  transparency = true,
}
```

### Larger scrollback / persistent undo

```lua
-- options.lua
o.scrollback = 10000
o.undofile = true
```

### Auto-save on focus loss

```lua
-- autocmds.lua
autocmd({ "FocusLost", "InsertLeave" }, {
  pattern = "*",
  callback = function()
    if vim.bo.modified and vim.bo.buftype == "" then
      vim.cmd("silent! write")
    end
  end,
})
```

### Hop (fast motion) — add plugin

```lua
-- plugins/init.lua
{
  "phaazon/hop.nvim",
  branch = "v2",
  cmd = { "HopWord", "HopLine" },
  config = function()
    require("hop").setup()
  end,
},
-- mappings.lua
map("n", "s", "<cmd>HopWord<cr>")
```

### Git integration (already in NvChad)

NvChad includes gitsigns and lazygit integration. Press `<Space>gt` for git status (check cheatsheet with `<Space>h`).

---

## Troubleshooting

### `:messages` shows errors on startup

Read the first error — usually a missing dependency or typo in config. Test with:

```bash
nvim --clean   # no config
nvim -V1       # verbose startup log
```

### Plugin conflict

Disable suspects one at a time in `plugins/init.lua` (comment out), `:Lazy sync`, restart.

### Theme looks wrong after update

```bash
rm -rf ~/.local/share/nvim/base46
nvim   # regenerates theme cache
```

### Reset to last committed config

```bash
cd ~/.config/nvim
git checkout -- .
git clean -fd
```

---

## Further Reading

- [NvChad docs](https://nvchad.com/docs/quickstart/install)
- [NvChad wiki / config](https://github.com/NvChad/NvChad)
- [Lazy.nvim docs](https://github.com/folke/lazy.nvim)
- [conform.nvim](https://github.com/stevearc/conform.nvim)
- [nvim-dap](https://github.com/mfussenegger/nvim-dap)
- [Neovim LSP guide](https://neovim.io/doc/user/lsp.html)
