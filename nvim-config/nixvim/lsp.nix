{ lib, pkgs, ... }:

let
  # keep the system's own server first on PATH if there is one
  server =
    extra:
    {
      enable = true;
      packageFallback = true;
    }
    // extra;

  telescope = picker: {
    __raw = ''function() require("telescope.builtin").${picker}() end'';
  };

  keymap = key: action: desc: {
    inherit key action;
    options = {
      inherit desc;
      silent = true;
    };
  };

  jsFiletypes = [
    "typescript"
    "typescriptreact"
    "javascript"
    "javascriptreact"
  ];
  jsRoots = [
    "package.json"
    "tsconfig.json"
    "jsconfig.json"
  ];
in
{
  # provides the default cmd/filetypes/root_markers for each server
  plugins.lspconfig.enable = true;

  lsp = {
    servers = {
      pyright = server { };
      jsonls = server { };
      clangd = server { config.cmd = [ "clangd" ]; };
      rust_analyzer = server { config.cmd = [ "rust-analyzer" ]; };
      eslint = server { };
      oxlint = server { };
      oxfmt = server { };

      lua_ls = server {
        config.settings.Lua = {
          diagnostics.globals = [ "vim" ];
          workspace = {
            library.__raw = ''vim.api.nvim_get_runtime_file("", true)'';
            checkThirdParty = false;
          };
        };
      };

      typescript-language-server = server {
        package = pkgs.typescript-language-server;
        config = {
          cmd = [
            "typescript-language-server"
            "--stdio"
          ];
          filetypes = jsFiletypes;
          root_markers = jsRoots;
          root_dir.__raw = ''
            function(bufnr, on_dir)
              on_dir(vim.fs.root(bufnr, ${lib.nixvim.toLuaObject jsRoots}))
            end
          '';
        };
      };
    };

    keymaps = [
      (keymap "<leader>la" { __raw = "vim.lsp.buf.code_action"; } "LSP code action")
      (keymap "gr" (telescope "lsp_references") "List references (Telescope)")
      (keymap "gd" (telescope "lsp_definitions") "Go to definition")
      (keymap "<leader>lr" { __raw = "vim.lsp.buf.rename"; } "Rename")
    ];

    onAttach = ''
      client.server_capabilities.documentHighlightProvider = false
    '';
  };
}
