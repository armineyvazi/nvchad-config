local dap = require "dap"
local dapui = require "dapui"

dapui.setup()
require("dap-go").setup()

dap.listeners.after.event_initialized["dapui_config"] = function()
  dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
  dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
  dapui.close()
end

local map = vim.keymap.set

map("n", "<leader>db", function()
  dap.toggle_breakpoint()
end, { desc = "Toggle breakpoint" })

map("n", "<leader>dc", function()
  dap.continue()
end, { desc = "Start/Continue debug" })

map("n", "<leader>di", function()
  dap.step_into()
end, { desc = "Step into" })

map("n", "<leader>do", function()
  dap.step_over()
end, { desc = "Step over" })

map("n", "<leader>dO", function()
  dap.step_out()
end, { desc = "Step out" })

map("n", "<leader>dt", function()
  dap.terminate()
end, { desc = "Terminate debug" })

map("n", "<leader>du", function()
  dapui.toggle()
end, { desc = "Toggle DAP UI" })
