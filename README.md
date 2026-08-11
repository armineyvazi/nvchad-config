# NvChad Config

Personal [NvChad](https://github.com/NvChad/NvChad) configuration for **macOS** and **Linux**, tuned for **Go**, **C/C++**, and **Rust** development with LSP, formatting, debugging, and AI assistance.

Based on the official [NvChad starter](https://github.com/NvChad/starter) template — NvChad itself is loaded as a plugin, and this repo holds only your overrides.

## Features

| Area | What's included |
|------|-----------------|
| **Theme** | `dark_horizon` (change in `lua/chadrc.lua`) |
| **Languages** | Go, C, C++, Rust, Lua, HTML, CSS |
| **LSP** | gopls, clangd, rust-analyzer (via Mason) |
| **Formatting** | conform.nvim — goimports/gofmt, clang-format, rustfmt, stylua |
| **Debugging** | nvim-dap + dap-ui + dap-go (Go breakpoints & stepping) |
| **AI** | [Avante.nvim](https://github.com/yetone/avante.nvim) with Claude provider |
| **Templates** | Auto-generated boilerplate for new `.go`, `.c`, `.cpp`, `.h`, `.rs` files |

## Prerequisites

You need **Neovim 0.10+** (0.11 recommended for the native LSP API), `git`, `curl`, a C compiler, and `make` (Avante builds a native binary).

Mason installs most LSP servers on first launch. Install language toolchains and formatters as needed.

### macOS (Homebrew)

```bash
brew install neovim git curl go rust stylua cmake bear
brew install llvm   # clang-format / clangd (or use Xcode CLT)
```

### Linux

#### Ubuntu / Debian

```bash
sudo apt update
sudo apt install -y git curl build-essential cmake bear unzip tar

# Neovim 0.10+ — prefer AppImage or official PPA if apt is too old
sudo apt install -y neovim
# or: https://github.com/neovim/neovim/releases (AppImage / .deb)

# Language toolchains & formatters
sudo apt install -y golang-go clangd clang-format
# Rust (recommended installer):
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
# stylua (optional; Mason can also install it):
cargo install stylua
```

#### Fedora / RHEL

```bash
sudo dnf install -y git curl neovim gcc make cmake bear unzip tar
sudo dnf install -y golang clang-tools-extra   # clangd + clang-format
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
cargo install stylua   # optional
```

#### Arch Linux

```bash
sudo pacman -S --needed neovim git curl base-devel cmake bear go rust stylua clang
```

#### Nerd Font (recommended on Linux)

NvChad icons look best with a [Nerd Font](https://www.nerdfonts.com/) (e.g. JetBrainsMono Nerd Font) set as your terminal font.

## Installation

Works the same on macOS and Linux.

### Fresh install (new machine)

```bash
# Back up existing config if any
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null
mv ~/.local/share/nvim ~/.local/share/nvim.bak 2>/dev/null

# Clone this repo as your Neovim config
git clone https://github.com/armineyvazi/nvchad-config.git ~/.config/nvim
# SSH alternative:
# git clone git@github.com:armineyvazi/nvchad-config.git ~/.config/nvim

# Launch Neovim — Lazy.nvim and Mason will bootstrap automatically
nvim
```

On first launch:

1. **Lazy.nvim** clones all plugins (may take a minute; Avante may compile with `make`).
2. Open Mason with `<Space>cm` and confirm these are installed (auto-installed via `chadrc.lua`):
   - gopls, clangd, clang-format, rust-analyzer, codelldb, delve
3. Run `:MasonToolsInstall` if anything is missing.

### Update config on an existing install

```bash
cd ~/.config/nvim
git pull
nvim   # Lazy syncs plugin changes automatically
```

Inside Neovim, force a plugin sync:

```vim
:Lazy sync
```

## Quick Start

| Key | Action |
|-----|--------|
| `<Space>` | Leader key (press before shortcuts below) |
| `;` | Enter command mode (`:`) |
| `jk` | Exit insert mode (instead of Esc) |
| `<Space>ff` | Find files (Telescope) |
| `<Space>fw` | Find word in project |
| `<Space>fa` | Find all (grep) |
| `<Space>fh` | Search command history |
| `<Space>th` | Toggle theme |
| `<Space>ch` | Theme picker |
| `<Space>cm` | Mason (LSP/formatters) |
| `<Space>h` | NvCheatsheet (all default mappings) |
| `gd` | Go to definition |
| `gr` | References |
| `K` | Hover documentation |
| `<Space>ca` | Code actions |
| `<Space>lf` | Format buffer (conform.nvim) |

### Debugging (Go)

| Key | Action |
|-----|--------|
| `<Space>db` | Toggle breakpoint |
| `<Space>dc` | Start / continue |
| `<Space>di` | Step into |
| `<Space>do` | Step over |
| `<Space>dO` | Step out |
| `<Space>dt` | Terminate session |
| `<Space>du` | Toggle DAP UI panel |

Requires [delve](https://github.com/go-delve/delve) (`go install github.com/go-delve/delve/cmd/dlv@latest` or via Mason).

## Language Setup Notes

### Go

- Open the folder containing `go.mod`, not a single file.
- LSP: **gopls** (auto via Mason).
- Format on save: **goimports** then **gofmt**.
- New `.go` files get a `package main` template for `main.go`, or `package <dirname>` otherwise.

### C / C++

- **clangd** needs `compile_commands.json` at the project root:
  ```bash
  cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
  ln -sf build/compile_commands.json .
  # or: bear -- make
  ```
- Format on save: **clang-format**.

### Rust

- Open the crate root (directory with `Cargo.toml`).
- **rust-analyzer** runs clippy on save.
- Format on save: **rustfmt**.

## AI Assistant (Avante)

[Avante.nvim](https://github.com/yetone/avante.nvim) is configured with the **Claude** provider. Set your API key before use:

```bash
export ANTHROPIC_API_KEY="your-key-here"
```

Add that to your shell profile (`~/.zshrc`) for persistence. Open Avante with its default keymap (check `:help avante` after install, or run `:Avante`).

To switch provider (OpenAI, Azure, etc.), edit `provider` in `lua/plugins/init.lua`.

## Project Structure

```
~/.config/nvim/
├── init.lua                 # Entry point — bootstraps Lazy + NvChad
├── lazy-lock.json           # Pinned plugin versions (commit this)
├── lua/
│   ├── chadrc.lua           # Theme, Mason packages, UI options
│   ├── options.lua          # Neovim options (extends nvchad.options)
│   ├── mappings.lua         # Keymaps (extends nvchad.mappings)
│   ├── autocmds.lua         # File templates + NvChad autocmds
│   ├── plugins/
│   │   └── init.lua         # Extra plugins (LSP, DAP, Avante, treesitter)
│   └── configs/
│       ├── lazy.lua         # Lazy.nvim performance settings
│       ├── lspconfig.lua    # gopls, clangd, rust-analyzer
│       ├── conform.lua      # Format-on-save rules
│       └── dap.lua          # Debug keymaps + DAP UI
└── docs/
    └── CUSTOMIZATION.md     # Deep guide: themes, plugins, LSP, etc.
```

## Customization

See **[docs/CUSTOMIZATION.md](docs/CUSTOMIZATION.md)** for a full guide on:

- Changing themes and colors
- Adding plugins
- Configuring LSP servers
- Writing custom keymaps and autocmds
- Mason package management
- Troubleshooting common issues

Quick examples:

```lua
-- lua/chadrc.lua — change theme
M.base46 = { theme = "chadracula" }   -- run :TcTheme to browse all

-- lua/mappings.lua — add a keymap
map("n", "<leader>w", "<cmd>w<cr>", { desc = "Save file" })

-- lua/plugins/init.lua — add a plugin
{ "folke/todo-comments.nvim", event = "VeryLazy" },
```

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Plugins not loading | `:Lazy sync` then restart Neovim |
| LSP not attaching | `:Mason` → install server → `:LspRestart` |
| clangd errors on C project | Generate `compile_commands.json` (see above) |
| rust-analyzer not working | Open folder with `Cargo.toml`, not a lone `.rs` |
| Format on save fails | Install formatter in Mason (`clang-format`, `stylua`, etc.) |
| Broken config after edit | `nvim --clean` to test, or restore from git |

Reset plugin data (nuclear option):

```bash
rm -rf ~/.local/share/nvim/lazy
rm -rf ~/.local/share/nvim/base46
nvim   # re-downloads everything
```

## Credits

- [NvChad](https://github.com/NvChad/NvChad) — base framework
- [NvChad starter](https://github.com/NvChad/starter) — config template
- [LazyVim starter](https://github.com/LazyVim/starter) — inspiration for the starter pattern

## License

Same as NvChad starter (GPL-3.0). See [LICENSE](LICENSE).
