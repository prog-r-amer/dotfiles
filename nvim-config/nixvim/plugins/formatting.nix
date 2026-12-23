{ pkgs, ... }:

let
  js = [
    "prettier"
    "oxfmt"
    "eslint_d"
  ];
  # true if the file belongs to a project configured for Oxlint
  oxlintRoot = ''
    vim.fs.root(ctx.dirname, {
      ".oxlintrc.json",
      ".oxlintrc.jsonc",
      "oxlint.config.ts",
      "oxlint.config.mjs",
      "oxlint.config.js",
    })
  '';
  onlyOxlint = {
    cwd.__raw = "function(_, ctx) return ${oxlintRoot} end";
    require_cwd = true;
    condition.__raw = "function(_, ctx) return ${oxlintRoot} ~= nil end";
  };
  unlessOxlint.condition.__raw = "function(_, ctx) return ${oxlintRoot} == nil end";
in
{
  plugins.conform-nvim = {
    enable = true;
    autoInstall.enable = false;
    settings = {
      formatters_by_ft = {
        json = [ "prettier" ];
        lua = [ "stylua" ];
        html = [ "prettier" ];
        typescript = js;
        typescriptreact = js;
        typst = [ "typstyle" ];
        css = [ "prettier" ];
        swift = [ "swiftformat" ];
      };
      formatters = {
        oxfmt = onlyOxlint;
        oxlint = onlyOxlint;
        eslint_d = unlessOxlint;
        prettier = unlessOxlint;
      };
      format_after_save = {
        timeout_ms = 500;
        lsp_format = "fallback";
        async = true;
      };
    };
  };

  extraPackagesAfter = with pkgs; [
    prettier
    stylua
    typstyle
    eslint_d
    oxfmt
    shfmt
    shellcheck
    python3Packages.flake8
  ];
}
