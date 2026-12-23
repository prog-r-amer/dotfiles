{ lib, pkgs, ... }:

let
  call = body: { __raw = "function() ${body} end"; };
in
{
  plugins.dap.enable = true;

  extraPackagesAfter = [ pkgs.gdb ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>tb";
      action = call ''require("dap").toggle_breakpoint()'';
      options.desc = "Debug: Toggle Breakpoint";
    }
    {
      mode = "n";
      key = "<leader>tc";
      action = call ''require("dap").continue()'';
      options.desc = "Debug: Start/Continue";
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>th";
      action = call ''
        local view = require("dap.ui.widgets").hover()
        local win, buf = view.win, vim.api.nvim_win_get_buf(view.win)
        local function close()
          if vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_win_close(win, true)
          end
        end
        for _, key in ipairs({ "q", "<Esc>" }) do
          vim.keymap.set("n", key, close, { buffer = buf, nowait = true })
        end
        vim.api.nvim_create_autocmd("WinLeave", {
          buffer = buf,
          once = true,
          callback = function()
            vim.schedule(close)
          end,
        })
      '';
      options.desc = "Debug: Inspect value under cursor";
    }
  ];

  extraConfigLua = ''
    local js_debug = ${lib.nixvim.toLuaObject (lib.getExe pkgs.vscode-js-debug)}
    ${builtins.readFile ../lua/dap.lua}
  '';
}
