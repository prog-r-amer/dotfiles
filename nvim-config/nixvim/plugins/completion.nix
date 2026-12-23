{
  plugins.cmp = {
    enable = true;
    autoEnableSources = false;
    settings = {
      mapping.__raw = ''
        require("cmp").mapping.preset.insert({
          ["<CR>"] = require("cmp").mapping.confirm({ select = true }),
          ["<C-Space>"] = require("cmp").mapping.complete(),
        })
      '';
      sources = [
        {
          name = "nvim_lsp";
          entry_filter.__raw = ''
            function(entry)
              return entry:get_kind() ~= require("cmp.types").lsp.CompletionItemKind.Snippet
            end
          '';
        }
        { name = "buffer"; }
        { name = "path"; }
      ];
    };
  };

  plugins.cmp-nvim-lsp.enable = true;
  plugins.cmp-buffer.enable = true;
  plugins.cmp-path.enable = true;
}
