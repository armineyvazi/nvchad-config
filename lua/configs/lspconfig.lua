require("nvchad.configs.lspconfig").defaults()

-- Neovim 0.11+ native LSP API (same pattern NvChad uses for lua_ls)

vim.lsp.enable { "html", "cssls" }

-- Go: gopls auto-finds go.mod and handles cross-file navigation well
vim.lsp.config("gopls", {
  settings = {
    gopls = {
      completeUnimported = true,
      usePlaceholders = true,
      analyses = {
        unusedparams = true,
        shadow = true,
      },
      staticcheck = true,
      gofumpt = false,
    },
  },
})
vim.lsp.enable "gopls"

-- C / C++: clangd needs compile_commands.json at project root (like go.mod for Go)
-- Generate with: cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON  OR  bear -- make
vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
  },
})
vim.lsp.enable "clangd"

-- Rust: rust-analyzer needs a Cargo.toml workspace (open the crate root, not a lone .rs file)
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      imports = {
        granularity = { group = "module" },
        prefix = "self",
      },
      cargo = {
        allFeatures = true,
        loadOutDirsFromCheck = true,
      },
      procMacro = { enable = true },
      checkOnSave = { command = "clippy" },
    },
  },
})
vim.lsp.enable "rust_analyzer"
