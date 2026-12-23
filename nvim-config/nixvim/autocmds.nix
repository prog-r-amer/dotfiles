{
  autoCmd = [
    {
      event = "CursorHold";
      callback.__raw = ''
        function()
          vim.diagnostic.open_float(nil, { scope = "cursor", focus = false })
        end
      '';
    }
    {
      event = "FileType";
      pattern = "help";
      callback.__raw = ''
        function()
          vim.bo.buflisted = true
        end
      '';
    }
  ];

  # open :h / :help in a new tab
  extraConfigLua = ''
    for _, word in ipairs({ "h", "help" }) do
      vim.keymap.set("ca", word, function()
        if vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == word then
          return "tab help"
        end
        return word
      end, { expr = true })
    end
  '';
}
