require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd

-- ── Persian / BiDi — structured files ───────────────────────────────────────
-- Use FileType (not BufRead) so the filetype is guaranteed to be known.
-- For JSON/YAML/etc: structure must stay LTR; termbidi=true (set globally in
-- options.lua) lets WezTerm's Unicode BiDi Algorithm render Persian values RTL
-- inline, without reversing brackets, colons, or English keys.
-- Never touch termbidi here — it is a global option, not per-buffer.
autocmd("FileType", {
  group = vim.api.nvim_create_augroup("PersianBidi", { clear = true }),
  pattern = { "json", "yaml", "toml", "xml", "html" },
  callback = function()
    vim.opt_local.rightleft = false
    vim.opt_local.rightleftcmd = ""
    vim.w.persian_mode = 0 -- reset cycle counter for this window
  end,
})

-- Go: package main + func main for main.go; package <dir> for everything else
autocmd("BufNewFile", {
  pattern = "*.go",
  callback = function()
    local fname = vim.fn.expand "%:t:r"
    local lines
    if fname == "main" then
      lines = {
        "package main",
        "",
        'import "fmt"',
        "",
        "func main() {",
        '\tfmt.Println("Hello, World!")',
        "}",
      }
    else
      local pkg = vim.fn.expand "%:p:h:t" -- parent directory name
      lines = { "package " .. pkg, "" }
    end
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { #lines, 0 })
  end,
})

-- C: basic stdio template
autocmd("BufNewFile", {
  pattern = "*.c",
  callback = function()
    local lines = {
      "#include <stdio.h>",
      "#include <stdlib.h>",
      "",
      "int main(void) {",
      "    ",
      "    return 0;",
      "}",
    }
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 5, 4 })
  end,
})

-- C++: iostream template
autocmd("BufNewFile", {
  pattern = "*.cpp",
  callback = function()
    local lines = {
      "#include <iostream>",
      "",
      "int main() {",
      "    ",
      "    return 0;",
      "}",
    }
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 4, 4 })
  end,
})

-- C header: include guard based on filename
autocmd("BufNewFile", {
  pattern = "*.h",
  callback = function()
    local fname = vim.fn.expand "%:t:r"
    local guard = fname:upper() .. "_H"
    local lines = {
      "#ifndef " .. guard,
      "#define " .. guard,
      "",
      "",
      "",
      "#endif // " .. guard,
    }
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 4, 0 })
  end,
})

-- Rust: fn main template
autocmd("BufNewFile", {
  pattern = "*.rs",
  callback = function()
    local lines = {
      "fn main() {",
      '    println!("Hello, World!");',
      "}",
    }
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 2, 4 })
  end,
})
