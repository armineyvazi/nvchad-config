require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

map("n", "<leader>fm", function()
  vim.cmd "%!python3 -c \"import sys,json; print(json.dumps(json.load(sys.stdin), indent=4, ensure_ascii=False))\"" 
end, { desc = "Format JSON (pretty print)" })

map("n", "<leader>lp", function()
  -- Three-state cycle (stored per-window so splits are independent):
  --   0 → Terminal BiDi  (WezTerm handles mixed LTR/RTL — best for JSON)
  --   1 → Full RTL       (Neovim flips whole buffer — best for pure Persian)
  --   2 → LTR            (everything off)
  -- NOTE: `(x or 0 + 1)` is wrong in Lua — `or` binds looser than `+`,
  -- so it parses as `(x or 1)`, not `(x + 1)`. Use explicit nil check.
  local current = vim.w.persian_mode
  if current == nil then current = -1 end
  local state = (current + 1) % 3
  vim.w.persian_mode = state
  if state == 0 then
    vim.opt_local.termbidi = true
    vim.opt_local.rightleft = false
    vim.opt_local.rightleftcmd = ""
    vim.notify("[BiDi] Terminal BiDi — mixed JSON/Persian", vim.log.levels.INFO)
  elseif state == 1 then
    vim.opt_local.termbidi = false
    vim.opt_local.rightleft = true
    vim.opt_local.rightleftcmd = "search"
    vim.notify("[BiDi] Full RTL — pure Persian text", vim.log.levels.INFO)
  else
    vim.opt_local.termbidi = false
    vim.opt_local.rightleft = false
    vim.opt_local.rightleftcmd = ""
    vim.notify("[BiDi] OFF — standard LTR", vim.log.levels.INFO)
  end
end, { desc = "Cycle Persian/RTL mode (Terminal BiDi → Full RTL → LTR)" })
