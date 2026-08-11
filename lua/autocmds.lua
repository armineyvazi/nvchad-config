require "nvchad.autocmds"

local autocmd = vim.api.nvim_create_autocmd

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
