local dap = require("dap")

dap.adapters.codelldb = {
  type = "executable",
  command = "codelldb",
}

dap.configurations.zig = {
  {
    type = "codelldb",
    name = "zig launch",
    request = "launch",
    stopOnEntry = false,
    program = "${workspaceFolder}/zig-out/bin/zigex",
    cwd = "${workspaceFolder}",
    args = {},  -- add when necessary
  },
}
