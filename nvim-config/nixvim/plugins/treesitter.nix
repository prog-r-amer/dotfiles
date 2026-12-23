{ config, ... }:

let
  move = fn: {
    __raw = ''function() require("nvim-treesitter-textobjects.move").${fn}("@argument.outer") end'';
  };
in
{
  plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
      bash
      c
      cpp
      css
      html
      javascript
      json
      lua
      markdown
      markdown_inline
      nix
      python
      query
      regex
      rust
      scala
      toml
      tsx
      typescript
      typst
      vim
      vimdoc
      yaml
    ];
  };

  plugins.treesitter-textobjects.enable = true;

  keymaps = [
    {
      mode = "n";
      key = "<leader>w";
      action = move "goto_next_start";
    }
    {
      mode = "n";
      key = "<leader>b";
      action = move "goto_previous_start";
    }
  ];

  extraFiles = {
    "queries/typescript/textobjects.scm".source = ../../queries/typescript/textobjects.scm;
    "queries/tsx/textobjects.scm".source = ../../queries/tsx/textobjects.scm;
  };
}
