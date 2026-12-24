{ pkgs, ... }:

{
  globals = {
    mapleader = " ";
    loaded_netrw = 1;
    loaded_netrwPlugin = 1;
  };

  opts = {
    swapfile = false;
    expandtab = false;
    scrolloff = 8;
    tabstop = 3;
    shiftwidth = 3;
    autoindent = true;
    number = true;
    relativenumber = false;
    clipboard = "unnamedplus";
    cursorline = true;
    cursorlineopt = "number";
    ignorecase = true;
    smartcase = true;
    showbreak = "↪ ";
    background = "light";
    guicursor = "n-v-c:block-CursorICanSee/CursorICanSee,i-ci-ve:ver50-Cursor2/lCursor2,r-cr:hor20,o:hor50";
  };

  colorschemes.nightfox = {
    enable = true;
    flavor = "dawnfox";
    settings.options.terminal_colors = false;
  };

  # pi-nvim-transcript-settings
  extraConfigLua = ''
    if vim.g.pi_nvim_transcript then
	 	vim.g.clipboard = "osc52"
      vim.cmd.colorscheme("carbonfox") -- also sets background=dark
      -- hide markdown syntax such as ``` in normal mode, including on the cursor line
      vim.opt.conceallevel = 2
      vim.opt.concealcursor = "n"
    end
  '';

  # applied after the colorscheme
  highlightOverride = {
    CursorICanSee = {
      fg = "#FFD9DA";
      bg = "#FFD9DA";
    };
    Cursor2 = {
      fg = "red";
      bg = "red";
    };
    FlashChar.link = "Search";
    MarkSignHL = {
      fg = "#000000";
      bold = true;
    };
    MarkSignNumHL.link = "LineNr";
  };

  diagnostic.settings = {
    virtual_text = true;
    underline = true;
    signs = false;
  };

  # after the system's own PATH, so project or devshell tools win
  extraPackagesAfter = with pkgs; [
    git
    ripgrep
    fd
    fzf
  ];
}
