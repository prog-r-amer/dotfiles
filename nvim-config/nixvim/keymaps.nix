let
  map = mode: key: action: options: {
    inherit mode key action options;
  };
  silent.silent = true;
in
{
  keymaps = [
    (map "i" "<C-s>" "<C-o>:w<CR>" { desc = "Save file"; })
    (map "n" "<C-s>" ":w<CR>" { desc = "Save file"; })
    (map "n" "<S-l>" "<cmd>bnext<CR>" { desc = "Next buffer"; })
    (map "n" "<S-h>" "<cmd>bprevious<CR>" { desc = "Previous buffer"; })
    (map "n" "<S-r>" "^" silent)

    (map "n" "<leader>qo" {
      __raw = ''
        function()
          local current = vim.api.nvim_get_current_buf()
          for _, buf in ipairs(vim.api.nvim_list_bufs()) do
            if buf ~= current and vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buftype ~= "terminal" then
              vim.api.nvim_buf_delete(buf, { force = true })
            end
          end
        end
      '';
    } { desc = "Close other buffers"; })

    (map "n" "<leader>qd" {
      __raw = ''
        function()
          vim.api.nvim_buf_delete(vim.api.nvim_get_current_buf(), { force = false })
        end
      '';
    } { desc = "Delete buffer"; })

    (map "n" "<leader>md" "<cmd>delmarks! | delmarks a-zA-Z<cr>" { desc = "Clear all marks"; })
    (map "n" "<Esc>" "<cmd>noh<CR>" { })
    (map "n" "q:" "<nop>" { })
    (map "n" "<leader>c" "q:" (silent // { desc = "Command history"; }))
    (map [ "n" "v" ] "<leader>d" "\"_" { desc = "Use black hole register"; })
  ];
}
