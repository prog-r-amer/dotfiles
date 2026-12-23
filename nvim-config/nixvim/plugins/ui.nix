{ pkgs, ... }:

{
  plugins.web-devicons.enable = false;

  plugins.bufferline = {
    enable = true;
    settings.options = {
      always_show_bufferline = true;
      show_buffer_icons = false;
      show_buffer_close_icons = false;
    };
  };

  plugins.noice = {
    enable = true;
    settings = {
      lsp.override = {
        "vim.lsp.util.convert_input_to_markdown_lines" = true;
        "vim.lsp.util.stylize_markdown" = true;
        "cmp.entry.get_documentation" = true;
      };
      presets = {
        bottom_search = true;
        command_palette = true;
        long_message_to_split = true;
        inc_rename = false;
        lsp_doc_border = false;
      };
    };
  };

  plugins.trouble = {
    enable = true;
    settings.win.wo.wrap = true;
  };

  plugins.snacks = {
    enable = true;
    settings = {
      input.enabled = true;
      picker.enabled = true;
    };
  };

  plugins.fzf-lua = {
    enable = true;
    settings.files.path_shorten = 3;
  };

  plugins.which-key.enable = true;
  plugins.ts-comments.enable = true;
  plugins.neoconf.enable = true;

  plugins.codediff = {
    enable = true;
    settings.explorer.position = "bottom";
  };

  plugins.blame.enable = true;

  # noice uses nvim-notify for notifications
  extraPlugins = [ pkgs.vimPlugins.nvim-notify ];

  keymaps = [
    {
      mode = "n";
      key = "<leader>xx";
      action = "<cmd>Trouble diagnostics toggle<cr>";
      options.desc = "Diagnostics (Trouble)";
    }
    {
      mode = "n";
      key = "<leader>?";
      action.__raw = ''function() require("which-key").show({ global = false }) end'';
      options.desc = "Buffer Local Keymaps (which-key)";
    }
  ];
}
